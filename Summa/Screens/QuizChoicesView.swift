import SummaKit
import SwiftUI

/// Before checking: the options to choose from. Tapping one selects it.
struct QuizChoicesView: View {
    let question: QuizQuestion
    @Binding var selected: Int?

    var body: some View {
        VStack(spacing: 12) {
            ForEach(0..<question.options.count, id: \.self) { optionIndex in
                let option = question.options[optionIndex]
                let isSelected = selected == optionIndex
                Button {
                    selected = optionIndex
                } label: {
                    HStack(spacing: 14) {
                        Group {
                            if isSelected {
                                Diamond().fill(Theme.eggshell)
                            } else {
                                Diamond().stroke(Theme.text, lineWidth: 1.5).padding(1.4)
                            }
                        }
                        .frame(width: 16, height: 16)
                        Text(option)
                            .font(Theme.serif(18))
                            .lineSpacing(2)
                            .multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .frame(minHeight: 62)
                    .foregroundStyle(isSelected ? Theme.eggshell : Theme.text)
                    .background(isSelected ? Theme.green : Color.clear)
                    .overlay(Rectangle().strokeBorder(isSelected ? Theme.green : Theme.text, lineWidth: 1.5))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("option-\(optionIndex)")
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(.top, 26)
    }
}
