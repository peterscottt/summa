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
}
