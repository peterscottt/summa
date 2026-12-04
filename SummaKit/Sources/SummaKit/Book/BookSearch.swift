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
        let pattern = #"^\s*(I-II|II-II|III|I)[\s,.]*(?:q(?:uestion)?\.?\s*)?(\d+)(?:[\s,.]*(?:a(?:rt(?:icle)?)?\.?\s*)?(\d+))?\s*$"#
        let regex: NSRegularExpression
        do {
            regex = try NSRegularExpression(pattern: pattern, options: [.caseInsensitive])
        } catch {
            print("😡 ERROR: The citation pattern is not a valid regular expression. \(error.localizedDescription)")
            return nil
        }
        guard let match = regex.firstMatch(in: query, range: NSRange(query.startIndex..., in: query)),
              let partRange = Range(match.range(at: 1), in: query),
              let questionRange = Range(match.range(at: 2), in: query),
              let question = Int(query[questionRange])
        else { return nil }
        var article: Int?
        if let articleRange = Range(match.range(at: 3), in: query) {
            article = Int(query[articleRange])
        }
        return Citation(part: query[partRange].uppercased(), question: question, article: article)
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
