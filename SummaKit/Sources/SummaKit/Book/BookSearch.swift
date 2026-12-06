import Foundation

/// A place named by a citation such as "I-II q.94 a.2".
public struct Citation: Hashable, Sendable {
    public var part: String
    public var question: Int
    public var article: Int?
}

public struct BookSearchResult: Hashable, Sendable, Identifiable {
    public var articleID: String
    /// The passage the words were found in. Nil for a citation or a title match.
    public var passageID: String?
    /// The text around the match. Empty for a citation or a title match.
    public var snippet: String

    public var id: String { return articleID + "#" + (passageID ?? "") }
}

/// Search in the Book by word or by citation.
public enum BookSearch {
    /// Reads citations like "I-II q.94 a.2", "I-II, Q. 1, Art. 2", "i-ii 1 2" or "III q1".
    public static func citation(_ query: String) -> Citation? {
        // Make every form look alike: capital letters, with a space where a word or mark was.
        var cleaned = query.uppercased()
        for word in ["QUESTION", "ARTICLE", "ART", ",", "."] {
            cleaned = cleaned.replacingOccurrences(of: word, with: " ")
        }
        let pieces = cleaned.split(separator: " ")
        guard !pieces.isEmpty else { return nil }

        // The first piece must be one of the four parts.
        let part = String(pieces[0])
        guard ["I", "I-II", "II-II", "III"].contains(part) else { return nil }

        // Next comes the question number. "Q" may stand alone before it ("Q 94") or be joined to it ("Q94").
        var index = 1
        if index < pieces.count && pieces[index] == "Q" {
            index += 1
        }
        guard index < pieces.count, let question = number(in: String(pieces[index]), after: "Q") else { return nil }
        index += 1

        // The article number may follow, with "A" alone or joined in the same way.
        var article: Int?
        if index < pieces.count {
            if pieces[index] == "A" {
                index += 1
            }
            guard index < pieces.count, let found = number(in: String(pieces[index]), after: "A") else { return nil }
            article = found
            index += 1
        }

        // Anything left over means this was not a citation.
        guard index == pieces.count else { return nil }
        return Citation(part: part, question: question, article: article)
    }

    /// Turns "94", "Q94" or "A2" into a number. The letter in front may be left out.
    private static func number(in piece: String, after letter: Character) -> Int? {
        var digits = piece
        if digits.first == letter {
            digits.removeFirst()
        }
        guard let value = Int(digits), value > 0 else { return nil }
        return value
    }

    public static func search(_ query: String, in content: ContentStore, limit: Int = 50) -> [BookSearchResult] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 2 else { return [] }

        if let cite = citation(trimmed) {
            let articles = content.articles(inQuestion: "\(cite.part).\(cite.question)")
            return articles
                .filter { cite.article == nil || $0.number == cite.article }
                .map { BookSearchResult(articleID: $0.id, passageID: nil, snippet: "") }
        }

        var results: [BookSearchResult] = []
        let options: String.CompareOptions = [.caseInsensitive, .diacriticInsensitive]
        for article in content.bundle.articles {
            if article.title.range(of: trimmed, options: options) != nil {
                results.append(BookSearchResult(articleID: article.id, passageID: nil, snippet: ""))
                if results.count >= limit { return results }
            }
            for passage in content.passages(forArticle: article.id) {
                // Underscores mark italics in the source text and are not shown.
                let text = passage.text.replacingOccurrences(of: "_", with: "")
                guard let range = text.range(of: trimmed, options: options) else { continue }
                results.append(
                    BookSearchResult(articleID: article.id, passageID: passage.id, snippet: snippet(text, around: range))
                )
                if results.count >= limit { return results }
            }
        }
        return results
    }

    static func snippet(_ text: String, around range: Range<String.Index>, radius: Int = 40) -> String {
        let start = text.index(range.lowerBound, offsetBy: -radius, limitedBy: text.startIndex) ?? text.startIndex
        let end = text.index(range.upperBound, offsetBy: radius, limitedBy: text.endIndex) ?? text.endIndex
        var piece = String(text[start..<end]).replacingOccurrences(of: "\n", with: " ")
        if start > text.startIndex { piece = "…" + piece }
        if end < text.endIndex { piece += "…" }
        return piece
    }
}
