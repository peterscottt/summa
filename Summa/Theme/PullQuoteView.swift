import SwiftUI

/// A green rule down the left with quoted text in italics. Only for quoted text.
struct PullQuoteView: View {
    var label: String?
    let text: AttributedString
    var source: String?
    var size: CGFloat = 18

    var body: some View {
        HStack(alignment: .top, spacing: 13) {
            Rectangle().fill(Theme.green).frame(width: 3)
            VStack(alignment: .leading, spacing: 5) {
                if let label {
                    Text(label).summaLabel(tracking: 1.7)
                }
                Text(text)
                    .font(Theme.serif(size))
                    .italic()
                    .lineSpacing(5)
                    .foregroundStyle(Theme.text)
                if let source {
                    Text(source)
                        .font(Theme.serif(13))
                        .foregroundStyle(Theme.quiet)
                }
            }
            .padding(.vertical, 2)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}
