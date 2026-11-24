import SummaKit
import SwiftUI

/// One quiz question. Before an answer is checked it shows three choices.
/// After, it shows right or wrong, the source line and one sentence of why.
struct QuizView: View {
    @Environment(AppModel.self) private var model
    let articleID: String
    let index: Int
    /// The option the reader checked, once they have.
    let chosen: Int?

    @State private var selected: Int?

    var body: some View {
        let questions = model.content.quiz(forArticle: articleID)
        VStack(spacing: 0) {
            LessonHeader(minutesLeft: model.engine.minutesLeft, onClose: model.closeSession) { EmptyView() }
            if questions.indices.contains(index) {
                let question = questions[index]
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if chosen == nil, let article = model.content.article(articleID) {
                            LocationLine(parts: model.location(of: article))
                                .padding(.bottom, 18)
                        }
                        SectionLabel(title: "Quiz", trailing: "\(index + 1) of \(questions.count)")
                        Text(question.prompt)
                            .font(Theme.display(chosen == nil ? 30 : 26))
                            .lineSpacing(2)
                            .padding(.top, 20)
                            .accessibilityAddTraits(.isHeader)
                        if let chosen {
                            feedback(question, chosen: chosen)
                        } else {
                            choices(question)
                        }
                    }
                    .padding(.horizontal, Theme.pagePadding)
                    .padding(.top, 8)
                    .padding(.bottom, 24)
                }
                PinnedBottom(
                    progress: (Double(index) + (chosen == nil ? 0.1 : 1)) / Double(max(1, questions.count)),
                    progressLabel: "Quiz progress"
                ) {
                    Group {
                        if chosen == nil {
                            Button("Check") {
                                if let selected { model.answer(selected) }
                            }
                            .disabled(selected == nil)
                        } else {
                            Button {
                                model.advance()
                            } label: {
                                ArrowLabel(title: index + 1 < questions.count ? "Next" : "Finish")
                            }
                        }
                    }
                    .buttonStyle(MainButtonStyle())
                    .accessibilityIdentifier("primaryButton")
                    .padding(.top, 18)
                }
            }
        }
        .foregroundStyle(Theme.text)
    }

    // MARK: Before checking

    private func choices(_ question: QuizQuestion) -> some View {
        VStack(spacing: 12) {
            ForEach(Array(question.options.enumerated()), id: \.offset) { optionIndex, option in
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

    // MARK: After checking

    @ViewBuilder
    private func feedback(_ question: QuizQuestion, chosen: Int) -> some View {
        let wasRight = chosen == question.correctIndex
        HStack(spacing: 8) {
            Group {
                if wasRight {
                    CheckShape().stroke(Theme.green, lineWidth: 2)
                } else {
                    CrossShape().stroke(Theme.text, lineWidth: 2)
                }
            }
            .frame(width: 14, height: 12)
            Text(wasRight ? "Right" : "Not quite")
                .accessibilityIdentifier("verdict")
                .font(Theme.serif(15, weight: .semibold))
                .foregroundStyle(wasRight ? Theme.green : Theme.text)
        }
        .padding(.top, 14)
        .accessibilityElement(children: .combine)

        VStack(spacing: 10) {
            ForEach(Array(question.options.enumerated()), id: \.offset) { optionIndex, option in
                if optionIndex == question.correctIndex {
                    answerRow(option, label: wasRight ? "Your answer · Right" : "Right answer", style: .right)
                } else if optionIndex == chosen {
                    answerRow(option, label: "Your answer", style: .picked)
                } else {
                    answerRow(option, label: nil, style: .other)
                }
            }
        }
        .padding(.top, 14)

        if let evidence = try? model.content.text(at: question.evidence) {
            PullQuote(
                text: LessonText.quote("\u{201C}\(evidence)\u{201D}"),
                source: model.content.bundle.passages.first { $0.id == question.evidence.passageID }?.displayName
            )
            .accessibilityIdentifier("evidence")
            .padding(.top, 20)
        }
        Text(question.why)
            .accessibilityIdentifier("why")
            .font(Theme.serif(17))
            .lineSpacing(5)
            .padding(.top, 14)
    }

    private enum RowStyle { case right, picked, other }

    private func answerRow(_ option: String, label: String?, style: RowStyle) -> some View {
        HStack(spacing: 14) {
            Group {
                switch style {
                case .right: CheckShape().stroke(Theme.eggshell, lineWidth: 2).frame(width: 18, height: 14)
                case .picked: CrossShape().stroke(Theme.text, lineWidth: 2).frame(width: 14, height: 14)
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

struct CheckShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.34, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        return path
    }
}

struct CrossShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.move(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        return path
    }
}
