import Foundation

enum AppTab: String, CaseIterable {
    case map, book, mastery

    var title: String {
        switch self {
        case .map: return "Map"
        case .book: return "Book"
        case .mastery: return "Mastery"
        }
    }
}
