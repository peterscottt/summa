import SummaKit
import SwiftUI

/// Links to the question before and after this one in its part.
struct QuestionNeighboursView: View {
    let question: Question?
    @Environment(AppModel.self) private var model

    var body: some View {
        if let question {
            let previous = model.neighbourQuestion(of: question, forward: false)
            let next = model.neighbourQuestion(of: question, forward: true)
            HStack {
                if let previous {
                    Button {
                        model.bookPath = [.question(previous.id)]
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "chevron.left").resizable().scaledToFit().accessibilityHidden(true).frame(width: 7, height: 12)
                            Text("Question \(previous.number)")
                        }
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .accessibilityIdentifier(AccessibilityID.bookPrevious.rawValue)
                }
                Spacer()
                if let next {
                    Button {
                        model.bookPath = [.question(next.id)]
                    } label: {
                        HStack(spacing: 8) {
                            Text("Question \(next.number)")
                            Image(systemName: "chevron.right").resizable().scaledToFit().accessibilityHidden(true).frame(width: 7, height: 12)
                        }
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .accessibilityIdentifier(AccessibilityID.bookNext.rawValue)
                }
            }
            .buttonStyle(.plain)
            .font(Theme.serif(14, weight: .semibold))
            .foregroundStyle(Theme.green)
            .padding(.top, 14)
        }
    }
}
