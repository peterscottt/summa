import FirebaseAuth
import FirebaseFirestore
import Foundation
import SummaKit
import Testing
@testable import Summa

/// Tries things the app never does, straight against Firestore, to prove the
/// Security Rules refuse them. A refused read or write must throw.
@MainActor
@Suite(.serialized, .enabled("The Firebase Local Emulator is not running") { await Emulator.isRunning() })
struct SecurityRulesTests {
    private var db: Firestore { Firestore.firestore() }

    /// True when the error is Firestore's "permission denied".
    private func isPermissionDenied(_ error: any Error) -> Bool {
        let nsError = error as NSError
        return nsError.domain == FirestoreErrorDomain
            && nsError.code == FirestoreErrorCode.permissionDenied.rawValue
    }

    /// Runs an operation that must be refused, and checks it was refused for permission.
    private func expectRefused(_ label: String, _ operation: () async throws -> Void) async {
        do {
            try await operation()
            Issue.record("\(label) succeeded but should have been refused")
        } catch {
            #expect(isPermissionDenied(error), "\(label) failed, but not with permission-denied: \(error)")
        }
    }

    /// The five fields of a valid profile, with the same names the app writes.
    private func profileFields(name: String) throws -> [String: Any] {
        var profile = Profile()
        profile.displayName = name
        profile.joinedAt = Date(timeIntervalSince1970: 1000)
        return try Firestore.Encoder().encode(profile)
    }

    @Test func aReaderCannotReadAnotherReadersPrivateData() async throws {
        let a = try await Emulator.signInNewReader()
        let store = FirestoreUserStore(uid: a.uid)
        var settings = ReaderSettings()
        settings.defaultMinutes = 25
        try await store.saveSettings(settings)
        try await store.toggleBookmark("I-II.1", at: Date(timeIntervalSince1970: 1))

        _ = try await Emulator.signInNewReader()
        await expectRefused("Reading another reader's settings") {
            _ = try await db.collection("users").document(a.uid).getDocument()
        }
        await expectRefused("Listing another reader's bookmarks") {
            _ = try await db.collection("users").document(a.uid).collection("bookmarks").getDocuments()
        }
    }

    @Test func aReaderCannotWriteAnotherReadersPrivateData() async throws {
        let a = try await Emulator.signInNewReader()
        _ = try await Emulator.signInNewReader()
        await expectRefused("Writing another reader's settings") {
            try await db.collection("users").document(a.uid).setData(["defaultMinutes": 99])
        }
        await expectRefused("Writing another reader's bookmark") {
            try await db.collection("users").document(a.uid).collection("bookmarks").document("x")
                .setData(["targetID": "x"])
        }
    }

    @Test func aReaderCannotReadOrChangeAnotherReadersProfile() async throws {
        let a = try await Emulator.signInNewReader()
        var profile = Profile()
        profile.displayName = "Thomas"
        profile.joinedAt = Date(timeIntervalSince1970: 1000)
        try await FirestoreUserStore(uid: a.uid).saveProfile(profile)

        _ = try await Emulator.signInNewReader()
        let valid = try profileFields(name: "Intruder")
        await expectRefused("Reading another reader's profile") {
            _ = try await db.collection("profiles").document(a.uid).getDocument()
        }
        await expectRefused("Overwriting another reader's profile") {
            try await db.collection("profiles").document(a.uid).setData(valid)
        }
        await expectRefused("Deleting another reader's profile") {
            try await db.collection("profiles").document(a.uid).delete()
        }
    }

    @Test func aProfileWithAnExtraFieldIsRefused() async throws {
        let me = try await Emulator.signInNewReader()
        let document = db.collection("profiles").document(me.uid)
        var withExtra = try profileFields(name: "Thomas")
        withExtra["email"] = "x@example.com"
        await expectRefused("A profile with an extra email field") {
            try await document.setData(withExtra)
        }
        // The same five fields without the extra one are fine.
        try await document.setData(try profileFields(name: "Thomas"))
    }

    @Test func aDisplayNameOf31CharactersIsRefused() async throws {
        let me = try await Emulator.signInNewReader()
        let document = db.collection("profiles").document(me.uid)
        let tooLong = try profileFields(name: String(repeating: "a", count: 31))
        await expectRefused("A 31-character name") {
            try await document.setData(tooLong)
        }
        let empty = try profileFields(name: "")
        await expectRefused("An empty name") {
            try await document.setData(empty)
        }
        // Exactly 30 characters is allowed.
        try await document.setData(try profileFields(name: String(repeating: "a", count: 30)))
    }

    @Test func nobodySignedInCanReadAnything() async throws {
        let someone = try await Emulator.signInNewReader()
        try Auth.auth().signOut()
        await expectRefused("Reading a user document while signed out") {
            _ = try await db.collection("users").document(someone.uid).getDocument()
        }
        await expectRefused("Reading a profile while signed out") {
            _ = try await db.collection("profiles").document(someone.uid).getDocument()
        }
    }
}
