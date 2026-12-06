import FirebaseAuth
import FirebaseFirestore
import Foundation
import SummaKit
@testable import Summa

/// Thrown when the host app was not started with `-firebaseEmulator YES`.
enum EmulatorError: Error {
    case notPointedAtEmulator
}

/// Helpers for tests that talk to the Firebase Local Emulator on this Mac.
enum Emulator {
    /// A reader the tests just created.
    struct Reader {
        let uid: String
        let email: String
    }

    /// Only ever sent to the emulator on this Mac.
    static let password = "emulator-only-pass"

    /// True if anything answers on the emulator's auth port.
    static func isRunning() async -> Bool {
        guard let url = URL(string: "http://127.0.0.1:9099/") else {
            return false
        }
        do {
            _ = try await URLSession.shared.data(from: url)
            return true
        } catch {
            print("😡 ERROR: The Firebase Local Emulator did not answer. \(error.localizedDescription)")
            return false
        }
    }

    /// Stops a test cold unless the app is pointed at the emulator, so a test
    /// can never create an account on the real project.
    @MainActor
    static func requireEmulator() throws {
        guard LaunchArgument.usesFirebaseEmulator else {
            throw EmulatorError.notPointedAtEmulator
        }
    }

    /// Creates a brand new reader (which also signs them in).
    @MainActor
    static func signInNewReader() async throws -> Reader {
        try requireEmulator()
        let email = "unit-\(UUID().uuidString.prefix(8).lowercased())@example.com"
        let result = try await Auth.auth().createUser(withEmail: email, password: password)
        return Reader(uid: result.user.uid, email: email)
    }

    /// Signs back in as a reader made earlier.
    @MainActor
    static func signIn(email: String) async throws {
        try requireEmulator()
        _ = try await Auth.auth().signIn(withEmail: email, password: password)
    }
}
