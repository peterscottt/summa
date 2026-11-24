import SummaKit
import SwiftUI

/// Today's screen, with the lesson flow sliding over it.
struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            Group {
                switch model.tab {
                case .map: MapTab()
                case .book: BookTab()
                case .mastery: MasteryPlaceholderView()
                }
            }
            // The lesson covers this screen completely, so VoiceOver must not reach under it.
            .accessibilityHidden(model.showingSession || model.showingSettings || model.needsSignup)
            if model.showingSettings {
                SettingsView()
                    .transition(.move(edge: .trailing))
                    .zIndex(2)
            }
            if model.needsSignup {
                SignupFlowView()
                    .transition(.opacity)
                    .zIndex(3)
            }
            if model.showingSession {
                SessionFlowView()
                    .transition(.move(edge: .bottom))
                    .zIndex(1)
            }
        }
        .animation(.easeInOut(duration: 0.28), value: model.showingSession)
        .animation(.easeInOut(duration: 0.25), value: model.showingSettings)
        .animation(.easeInOut(duration: 0.3), value: model.needsSignup)
        .onChange(of: scenePhase, initial: true) { _, phase in
            if phase == .active {
                model.resume()
            } else {
                model.pause()
            }
        }
        .task {
            // The session clock. The model stops counting whenever the app is not in front.
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                model.tick()
            }
        }
    }
}

/// Shows the screen for the engine's current step.
struct SessionFlowView: View {
    @Environment(AppModel.self) private var model

    @ViewBuilder
    private func lessonQuestion(articleID: String, index: Int, chosen: Int?) -> some View {
        let questions = model.content.quiz(forArticle: articleID)
        if questions.indices.contains(index) {
            QuizView(question: questions[index], index: index, count: questions.count, chosen: chosen)
        }
    }

    @ViewBuilder
    private func reviewQuestion(index: Int, chosen: Int?) -> some View {
        let ids = model.engine.reviewQuestionIDs
        if ids.indices.contains(index), let question = model.content.quizQuestion(ids[index]) {
            QuizView(question: question, index: index, count: ids.count, chosen: chosen, isReview: true)
        }
    }

    var body: some View {
        @Bindable var model = model
        Group {
            switch model.step {
            case .setup:
                SetupView()
            case let .review(index):
                reviewQuestion(index: index, chosen: nil)
                    .id("review-\(index)")
            case let .reviewFeedback(index, chosen):
                reviewQuestion(index: index, chosen: chosen)
                    .id("review-feedback-\(index)")
            case let .terms(articleID, index):
                TermCardsView(articleID: articleID, index: index)
            case let .objections(articleID):
                ReadingView(articleID: articleID, part: .objections)
                    .id("objections-\(articleID)")
            case let .answer(articleID):
                ReadingView(articleID: articleID, part: .answer)
                    .id("answer-\(articleID)")
            case let .replies(articleID):
                ReadingView(articleID: articleID, part: .replies)
                    .id("replies-\(articleID)")
            case let .quiz(articleID, index):
                lessonQuestion(articleID: articleID, index: index, chosen: nil)
                    .id("quiz-\(articleID)-\(index)")
            case let .feedback(articleID, index, chosen):
                lessonQuestion(articleID: articleID, index: index, chosen: chosen)
                    .id("feedback-\(articleID)-\(index)")
            case let .handoff(nextArticleID):
                HandoffView(nextArticleID: nextArticleID)
            case .done:
                DoneView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.eggshell.ignoresSafeArea())
        .tint(Theme.text)
        .sheet(item: $model.openTerm) { term in
            TermCard(term: term, quote: nil)
                .padding(Theme.pagePadding)
                .presentationDetents([.medium])
                .presentationBackground(Theme.eggshell)
        }
        .opensTermCards(model: model)
    }
}

/// Stands in for the Mastery tab until the skill tree is built.
struct MasteryPlaceholderView: View {
    var body: some View {
        VStack(spacing: 0) {
            TilePattern(color: Theme.green, tile: 22).frame(height: 22).clipped()
            Spacer()
            Text("Mastery").font(Theme.display(34))
            Text("The skill tree is not built yet.")
                .font(Theme.serif(17))
                .foregroundStyle(Theme.quiet)
                .padding(.top, 8)
            Spacer()
            SummaTabBar()
        }
        .foregroundStyle(Theme.text)
        .background(Theme.eggshell.ignoresSafeArea())
    }
}
