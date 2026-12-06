import SwiftUI

/// The parts of the Summa, each opening to its questions.
struct BookPartsView: View {
    @Binding var openParts: Set<String>
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(spacing: 0) {
            ForEach(model.content.bundle.parts.sorted { $0.order < $1.order }) { part in
                let questions = model.content.questions(inPart: part.id)
                let isOpen = openParts.contains(part.id)
                Button {
                    if isOpen { openParts.remove(part.id) } else { openParts.insert(part.id) }
                } label: {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text("Part \(part.id)").font(Theme.display(24))
                        Text(questions.count == 1 ? "1 question" : "\(questions.count) questions")
                            .font(Theme.serif(13))
                            .foregroundStyle(Theme.quiet)
                        Spacer()
                        Image(systemName: isOpen ? "chevron.up" : "chevron.down")
                            .resizable()
                            .scaledToFit()
                            .accessibilityHidden(true)
                            .foregroundStyle(Theme.green)
                            .frame(width: 12, height: 7)
                    }
                    .frame(height: 54)
                    .overlay(alignment: .bottom) { Theme.green.frame(height: 1.5) }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityValue(isOpen ? "Open" : "Closed")
                if isOpen {
                    ForEach(questions) { question in
                        NavigationLink(value: BookRoute.question(question.id)) {
                            BookQuestionRowView(question: question)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("question-\(question.id)")
                    }
                }
            }
        }
        .padding(.top, 10)
    }
}
