import SwiftUI

/// One option on the feedback screen: the right answer, the reader's wrong pick, or another option.
struct AnswerRowView: View {
    enum RowStyle { case right, picked, other }

    let option: String
    let label: String?
    let style: RowStyle

    var body: some View {
        HStack(spacing: 14) {
            Group {
                switch style {
                case .right: Image(systemName: "checkmark").resizable().scaledToFit().accessibilityHidden(true).foregroundStyle(Theme.eggshell).frame(width: 18, height: 14)
                case .picked: Image(systemName: "xmark").resizable().scaledToFit().accessibilityHidden(true).foregroundStyle(Theme.text).frame(width: 14, height: 14)
                case .other: Diamond().stroke(Theme.faint, lineWidth: 1.5).frame(width: 13, height: 13)
                }
            }
            .frame(width: 18)
            VStack(alignment: .leading, spacing: 1) {
                if let label {
                    Text(label)
                        .font(Theme.serif(11, weight: .semibold))
                        .tracking(1.5)
                        .textCase(.uppercase)
                }
                Text(option)
                    .font(Theme.serif(18))
                    .lineSpacing(2)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .frame(minHeight: style == .other ? 52 : 60)
        .foregroundStyle(style == .right ? Theme.eggshell : (style == .picked ? Theme.text : Theme.quiet))
        .background(style == .right ? Theme.green : Color.clear)
        .overlay(
            Rectangle().strokeBorder(
                style == .right ? Theme.green : (style == .picked ? Theme.text : Theme.faint),
                lineWidth: style == .picked ? 2 : (style == .right ? 1.5 : 1)
            )
        )
        .accessibilityElement(children: .combine)
    }
}
