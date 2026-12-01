import Foundation

/// How far along something is: used for the diamonds beside questions and articles.
enum ReadStatus {
    case read, inProgress, notRead

    var label: String {
        switch self {
        case .read: return "Read"
        case .inProgress: return "In progress"
        case .notRead: return "Not read"
        }
    }
}
