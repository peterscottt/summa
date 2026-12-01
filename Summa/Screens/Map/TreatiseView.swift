import SwiftUI

struct TreatiseView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let treatise = model.treatise
        let questions = model.treatiseQuestions
        let done = questions.filter { model.status(of: $0) == .read }.count
        VStack(spacing: 0) {
            HStack {
                BackLinkView(title: "Map") { model.mapScreen = .wall }
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.top, 6)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .bottom, spacing: 20) {
                        TreatiseWindowView(statuses: questions.map { model.status(of: $0) })
                            .frame(width: 72, height: 117)
                        VStack(alignment: .leading, spacing: 8) {
                            if let treatise {
                                LocationLineView(parts: ["Part \(treatise.partID)", "Treatise"])
                                Text(treatise.title.replacingOccurrences(of: "Treatise on ", with: ""))
                                    .font(Theme.display(40))
                                    .minimumScaleFactor(0.7)
                                    .lineLimit(2)
                                    .accessibilityAddTraits(.isHeader)
                                Text("Questions \(treatise.firstQuestion) to \(treatise.lastQuestion)")
                                    .font(Theme.serif(14))
                                    .foregroundStyle(Theme.quiet)
                            }
                        }
                    }
                    .padding(.top, 10)
                    SectionLabelView(title: "Questions", trailing: "\(done) of \(questions.count) read")
                        .padding(.top, 24)
                    ForEach(questions) { question in
                        let isToday = model.currentArticle?.questionID == question.id && model.currentArticle != nil
                        Button {
                            if isToday {
                                model.mapScreen = .today
                            } else {
                                // Other questions open in the Book. Only lessons count.
                                model.bookPath = [.question(question.id)]
                                model.tab = .book
                            }
                        } label: {
                            TreatiseQuestionRowView(question: question, isToday: isToday)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("treatiseQuestion-\(question.id)")
                    }
                }
                .padding(.horizontal, Theme.pagePadding)
                .padding(.bottom, 16)
            }
            SummaTabBarView()
        }
        .foregroundStyle(Theme.text)
        .background(Theme.eggshell.ignoresSafeArea())
    }
}
