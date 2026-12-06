import SummaKit
import SwiftUI

/// Turns a passage of the Summa into styled text: key terms become tappable,
/// `_underscored_` words from the source become italics, and an optional
/// lead-in ("Objection 1.") is set in green.
enum LessonText {
    static let termScheme = "summa-term"

    static func termURL(_ id: String) -> URL? {
        return URL(string: "\(termScheme)://\(id)")
    }

    /// One attributed string per paragraph of the passage.
    static func paragraphs(
        of passage: Passage,
        leadIn: String? = nil,
        occurrences: [TermOccurrence] = [],
        raisedInitial: Bool = false,
        size: CGFloat = 18
    ) -> [AttributedString] {
        let font = Theme.serif(size)
        var result: [AttributedString] = []
        // Pointer offsets count Unicode scalars in the paragraphs joined by "\n".
        var paragraphStart = 0
        for index in 0..<passage.paragraphs.count {
            let paragraph = passage.paragraphs[index]
            let scalars = Array(paragraph.unicodeScalars)
            let local = occurrences.compactMap { occurrence -> (range: Range<Int>, termID: String)? in
                let start = occurrence.pointer.start - paragraphStart
                let end = occurrence.pointer.end - paragraphStart
                guard start >= 0, end <= scalars.count, start < end else {
                    print("😡 ERROR: Term \(occurrence.termID) has a range \(start)..<\(end) outside its paragraph of \(scalars.count) characters.")
                    return nil
                }
                return (start..<end, occurrence.termID)
            }
            var text = AttributedString()
            if index == 0, let leadIn {
                var lead = AttributedString(leadIn + " ")
                lead.font = Theme.serif(size, weight: .semibold)
                lead.foregroundColor = Theme.green
                text.append(lead)
            }
            text.append(styled(
                scalars, terms: local, raisedInitial: raisedInitial && index == 0, font: font, initialSize: size * 2.45
            ))
            result.append(text)
            paragraphStart += scalars.count + 1
        }
        return result
    }

    /// Plain quoted text with source italics applied and underscores removed.
    static func quote(_ raw: String) -> AttributedString {
        return styled(Array(raw.unicodeScalars), terms: [], raisedInitial: false, font: nil, initialSize: 44)
    }

    private static func styled(
        _ scalars: [Unicode.Scalar],
        terms: [(range: Range<Int>, termID: String)],
        raisedInitial: Bool,
        font: Font?,
        initialSize: CGFloat
    ) -> AttributedString {
        var output = AttributedString()
        var run = String.UnicodeScalarView()
        var runItalic = false
        var runTerm: String?
        var italic = false
        var isFirstLetter = raisedInitial

        func flush() {
            guard !run.isEmpty else { return }
            var piece = AttributedString(String(run))
            if runItalic, let font {
                piece.font = font.italic()
            }
            if let runTerm, let url = termURL(runTerm) {
                piece.link = url
                piece.foregroundColor = Theme.text
                piece.underlineStyle = Text.LineStyle(pattern: .dot, color: Theme.green)
            }
            output.append(piece)
            run = String.UnicodeScalarView()
        }

        for index in 0..<scalars.count {
            let scalar = scalars[index]
            if scalar == "_" {
                flush()
                italic.toggle()
                continue
            }
            if isFirstLetter {
                // A raised first letter that sits on the first line. SwiftUI text
                // cannot wrap lines around a true drop cap.
                var initial = AttributedString(String(scalar))
                initial.font = Theme.display(initialSize)
                initial.foregroundColor = Theme.green
                output.append(initial)
                isFirstLetter = false
                continue
            }
            let term = terms.first { $0.range.contains(index) }?.termID
            if term != runTerm || italic != runItalic {
                flush()
                runTerm = term
                runItalic = italic
            }
            run.append(scalar)
        }
        flush()
        return output
    }
}

extension Passage {
    /// How a passage is named beside a quote: "Objection 1", "Answer", and so on.
    var displayName: String {
        switch kind {
        case .objection: return "Objection \(number ?? 0)"
        case .onTheContrary: return "On the contrary"
        case .answer: return "Answer"
        case .reply: return "Reply to Objection \(number ?? 0)"
        }
    }
}

enum Roman {
    static func numeral(_ value: Int) -> String {
        let table: [(Int, String)] = [
            (1000, "M"), (900, "CM"), (500, "D"), (400, "CD"), (100, "C"), (90, "XC"),
            (50, "L"), (40, "XL"), (10, "X"), (9, "IX"), (5, "V"), (4, "IV"), (1, "I"),
        ]
        var remaining = value
        var result = ""
        for (amount, symbol) in table {
            while remaining >= amount {
                result += symbol
                remaining -= amount
            }
        }
        return result
    }
}
