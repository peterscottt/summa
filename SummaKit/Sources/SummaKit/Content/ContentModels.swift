import Foundation

/// A stretch of Summa text. Offsets count Unicode scalars in `Passage.text`
/// (the passage's paragraphs joined by "\n"), so they match Python string offsets.
/// A quote is never stored as copied text; it is always one of these.
public struct TextPointer: Codable, Hashable, Sendable {
    public var passageID: String
    public var start: Int
    public var end: Int
}

public struct Part: Codable, Hashable, Sendable, Identifiable {
    public var id: String
    public var title: String
    public var order: Int
}

public struct Treatise: Codable, Hashable, Sendable, Identifiable {
    public var id: String
    public var partID: String
    public var title: String
    public var firstQuestion: Int
    public var lastQuestion: Int
    public var hasLessons: Bool
}

public struct Question: Codable, Hashable, Sendable, Identifiable {
    public var id: String
    public var partID: String
    public var treatiseID: String
    public var number: Int
    public var title: String
    public var articleCount: Int
}

public struct Article: Codable, Hashable, Sendable, Identifiable {
    public var id: String
    public var questionID: String
    public var number: Int
    public var title: String
    public var wordCount: Int
    public var hasLesson: Bool
}

public enum PassageKind: String, Codable, Hashable, Sendable {
    case objection
    case onTheContrary
    case answer
    case reply
}

public struct Passage: Codable, Hashable, Sendable, Identifiable {
    public var id: String
    public var articleID: String
    public var kind: PassageKind
    /// Objection or reply number. Nil for "on the contrary" and the answer.
    public var number: Int?
    /// Position within the article, in reading order.
    public var order: Int
    public var paragraphs: [String]

    /// The text that `TextPointer` offsets index into.
    public var text: String { return paragraphs.joined(separator: "\n") }
}

public struct Term: Codable, Hashable, Sendable, Identifiable {
    public var id: String
    public var latin: String?
    public var english: String
    public var definition: String
    public var example: String?
    public var sourceQuote: TextPointer?
    public var conceptID: String?
}

/// A node on the Mastery skill tree. A concept is a key term placed in a branch.
public struct Concept: Codable, Hashable, Sendable, Identifiable {
    /// The same id as the term it stands for.
    public var id: String
    /// The area of the tree it belongs to, for example "Action".
    public var branch: String
    /// Concepts this one builds on.
    public var parentIDs: [String]
}

public struct TermOccurrence: Codable, Hashable, Sendable {
    public var termID: String
    public var pointer: TextPointer
}

public struct ArticleKeyTerms: Codable, Hashable, Sendable {
    public var articleID: String
    public var termIDs: [String]
}

public enum QuizType: String, Codable, Hashable, Sendable, CaseIterable {
    case says
    case means
    case argues

    /// Order the three questions are asked in.
    public var sortIndex: Int {
        switch self {
        case .says: return 0
        case .means: return 1
        case .argues: return 2
        }
    }
}

public enum QuizStatus: String, Codable, Hashable, Sendable {
    case draft
    case machinePassed
    case reviewedOnce
    case approved
    case retired
}

public struct QuizQuestion: Codable, Hashable, Sendable, Identifiable {
    public var id: String
    public var articleID: String
    public var type: QuizType
    public var prompt: String
    public var options: [String]
    public var correctIndex: Int
    public var evidence: TextPointer
    public var why: String
    public var status: QuizStatus
    public var checker1: String?
    public var checker2: String?
    public var version: Int
}

public struct ReadingOrderEntry: Codable, Hashable, Sendable {
    public var section: String
    public var order: Int
    public var articleID: String
}

/// The whole read-only content file that ships inside the app.
public struct ContentBundle: Codable, Hashable, Sendable {
    public var formatVersion: Int
    public var contentVersion: String
    public var parts: [Part]
    public var treatises: [Treatise]
    public var questions: [Question]
    public var articles: [Article]
    public var passages: [Passage]
    public var terms: [Term]
    public var termOccurrences: [TermOccurrence]
    public var articleKeyTerms: [ArticleKeyTerms]
    public var quizQuestions: [QuizQuestion]
    public var readingOrder: [ReadingOrderEntry]
    public var concepts: [Concept] = []
}
