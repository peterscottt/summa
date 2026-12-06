import Foundation

/// Accessibility identifiers used in more than one place. The UI tests find
/// controls by these exact strings, so a raw value must never change.
enum AccessibilityID: String {
    case primaryButton = "primaryButton"
    case bookPrevious = "bookPrevious"
    case bookNext = "bookNext"
}

/// Testing launch arguments, such as `-resetStore YES`. The UI tests pass
/// these exact names.
enum LaunchArgument: String {
    case inMemoryStore = "inMemoryStore"
    case resetStore = "resetStore"
    case summaNow = "summaNow"
    case clockSpeed = "clockSpeed"
    case skipSignup = "skipSignup"
    case localStore = "localStore"
    case firebaseEmulator = "firebaseEmulator"

    /// True when the app was launched with `-localStore YES`: no sign-in, no Firebase.
    /// Only possible in a debug build, so a build for the App Store always uses accounts.
    static var usesLocalStore: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: LaunchArgument.localStore.rawValue)
        #else
        return false
        #endif
    }

    /// True when the app was launched with `-firebaseEmulator YES`: Firebase calls go to
    /// the Firebase Local Emulator on this Mac instead of the real project. Debug builds only.
    static var usesFirebaseEmulator: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: LaunchArgument.firebaseEmulator.rawValue)
        #else
        return false
        #endif
    }
}
