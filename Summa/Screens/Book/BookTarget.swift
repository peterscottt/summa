import Foundation

/// A place in the Book that a next or previous link leads to, with the words shown on the link.
struct BookTarget {
    var route: BookRoute
    var label: String
}
