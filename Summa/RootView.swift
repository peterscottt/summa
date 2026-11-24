import SummaKit
import SwiftUI

/// Today's screen, with the lesson flow sliding over it.
struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            TodayView()
            if model.showingSession {
                SessionFlowView()
                    .transition(.move(edge: .bottom))
                    .zIndex(1)
            }
        }
        .animation(.easeInOut(duration: 0.28), value: model.showingSession)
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

    var body: some View {
        @Bindable var model = model
        Group {
            switch model.step {
            case .setup:
                SetupView()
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
                QuizView(articleID: articleID, index: index, chosen: nil)
                    .id("quiz-\(articleID)-\(index)")
            case let .feedback(articleID, index, chosen):
                QuizView(articleID: articleID, index: index, chosen: chosen)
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
        .environment(\.openURL, OpenURLAction { url in
            guard url.scheme == LessonText.termScheme, let id = url.host() else {
                return .systemAction
            }
            model.openTerm = model.content.bundle.terms.first { $0.id == id }
            return .handled
        })
    }
}
