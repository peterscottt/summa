import Foundation

/// A stretch of Summa text. Offsets count Unicode scalars in `Passage.text`
/// (the passage's paragraphs joined by "\n"), so they match Python string offsets.
/// A quote is never stored as copied text; it is always one of these.
struct TextPointer: Codable, Hashable, Sendable {
    var passageID: String
    var start: Int
    var end: Int
}

struct Part: Codable, Hashable, Sendable, Identifiable {
    var id: String
    var title: String
    var order: Int
}

struct Treatise: Codable, Hashable, Sendable, Identifiable {
    var id: String
    var partID: String
    var title: String
    var firstQuestion: Int
    var lastQuestion: Int
    var hasLessons: Bool
}

struct Question: Codable, Hashable, Sendable, Identifiable {
    var id: String
    var partID: String
    var treatiseID: String
    var number: Int
    var title: String
    var articleCount: Int
}

struct Article: Codable, Hashable, Sendable, Identifiable {
    var id: String
    var questionID: String
    var number: Int
    var title: String
    var wordCount: Int
    var hasLesson: Bool
}

enum PassageKind: String, Codable, Hashable, Sendable {
    case objection
    case onTheContrary
    case answer
    case reply
}

struct Passage: Codable, Hashable, Sendable, Identifiable {
    var id: String
    var articleID: String
    var kind: PassageKind
    /// Objection or reply number. Nil for "on the contrary" and the answer.
    var number: Int?
    /// Position within the article, in reading order.
    var order: Int
    var paragraphs: [String]

    /// The text that `TextPointer` offsets index into.
    var text: String { return paragraphs.joined(separator: "\n") }
}

struct Term: Codable, Hashable, Sendable, Identifiable {
    var id: String
    var latin: String?
    var english: String
    var definition: String
    var example: String?
    var sourceQuote: TextPointer?
    var conceptID: String?
}

/// A node on the Mastery skill tree. A concept is a key term placed in a branch.
struct Concept: Codable, Hashable, Sendable, Identifiable {
    /// The same id as the term it stands for.
    var id: String
    /// The area of the tree it belongs to, for example "Action".
    var branch: String
    /// Concepts this one builds on.
    var parentIDs: [String]
}

struct TermOccurrence: Codable, Hashable, Sendable {
    var termID: String
    var pointer: TextPointer
}

struct ArticleKeyTerms: Codable, Hashable, Sendable {
    var articleID: String
    var termIDs: [String]
}

enum QuizType: String, Codable, Hashable, Sendable, CaseIterable {
    case says
    case means
    case argues

    /// Order the three questions are asked in.
    var sortIndex: Int {
        switch self {
        case .says: return 0
        case .means: return 1
        case .argues: return 2
        }
    }
}

enum QuizStatus: String, Codable, Hashable, Sendable {
    case draft
    case machinePassed
    case reviewedOnce
    case approved
    case retired
}

struct QuizQuestion: Codable, Hashable, Sendable, Identifiable {
    var id: String
    var articleID: String
    var type: QuizType
    var prompt: String
    var options: [String]
    var correctIndex: Int
    var evidence: TextPointer
    var why: String
    var status: QuizStatus
    var checker1: String?
    var checker2: String?
    var version: Int
}

struct ReadingOrderEntry: Codable, Hashable, Sendable {
    var section: String
    var order: Int
    var articleID: String
}

/// The whole read-only content file that ships inside the app.
struct ContentBundle: Codable, Hashable, Sendable {
    var formatVersion: Int
    var contentVersion: String
    var parts: [Part]
    var treatises: [Treatise]
    var questions: [Question]
    var articles: [Article]
    var passages: [Passage]
    var terms: [Term]
    var termOccurrences: [TermOccurrence]
    var articleKeyTerms: [ArticleKeyTerms]
    var quizQuestions: [QuizQuestion]
    var readingOrder: [ReadingOrderEntry]
    var concepts: [Concept] = []
}
