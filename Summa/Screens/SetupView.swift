import SummaKit
import SwiftUI

/// Minutes and intention. Both start blank every day, and Begin stays locked
/// until both are set.
struct SetupView: View {
    @Environment(AppModel.self) private var model
    @State private var minutes = 0
    @State private var intention = ""
    @FocusState private var intentionFocused: Bool

    private var canBegin: Bool {
        return SessionEngine.canStart(minutes: minutes, intention: intention)
    }

    var body: some View {
        VStack(spacing: 0) {
            LessonHeader(minutesLeft: nil, onClose: model.closeSession) { EmptyView() }
            ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let article = model.currentArticle {
                        LocationLine(parts: model.location(of: article))
                        Text(article.title)
                            .font(Theme.display(32))
                            .padding(.top, 6)
                            .accessibilityAddTraits(.isHeader)
                    }
                    SectionLabel(title: "Time").padding(.top, 30)
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text("\(minutes)")
                            .font(Theme.display(96))
                            .foregroundStyle(minutes == 0 ? Theme.quiet : Theme.text)
                            .contentTransition(.numericText())
                        Text("minutes").font(Theme.serif(18))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 8)
                    .accessibilityHidden(true)
                    MinutesBar(minutes: $minutes)
                        .padding(.top, 8)
                    Text("Your goal is \(model.minutesPerDay) minutes a day")
                        .font(Theme.serif(15))
                        .foregroundStyle(Theme.quiet)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 10)
                        .accessibilityIdentifier("paceGoal")
                    SectionLabel(title: "Intention").padding(.top, 30)
                    TextField(
                        "",
                        text: $intention,
                        prompt: Text("I am reading this for...").foregroundStyle(Theme.quiet)
                    )
                    .font(Theme.serif(18))
                    .focused($intentionFocused)
                    .submitLabel(.done)
                    .padding(.horizontal, 14)
                    .frame(height: 52)
                    .background(Theme.lightEggshell)
                    .overlay(Rectangle().strokeBorder(Theme.green, lineWidth: 1.5))
                    .padding(.top, 16)
                    .accessibilityLabel("Intention")
                    .accessibilityIdentifier("intentionField")
                    .id("intention")
                }
                .padding(.horizontal, Theme.pagePadding)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: intentionFocused) { _, focused in
                guard focused else { return }
                // Wait for the keyboard, then bring the field above it.
                Task {
                    do {
                        try await Task.sleep(for: .milliseconds(350))
                    } catch {
                        print("😡 ERROR: The wait for the keyboard was interrupted. \(error.localizedDescription)")
                    }
                    withAnimation { proxy.scrollTo("intention", anchor: .bottom) }
                }
            }
            }
            Button {
                intentionFocused = false
                model.begin(minutes: minutes, intention: intention)
            } label: {
                ArrowLabel(title: "Begin")
            }
            .buttonStyle(MainButtonStyle())
            .disabled(!canBegin)
            .accessibilityIdentifier("primaryButton")
            .padding(.top, 12)
            .padding(.horizontal, Theme.pagePadding)
            .padding(.bottom, 14)
        }
        .foregroundStyle(Theme.text)
        .animation(.snappy(duration: 0.15), value: minutes)
    }
}
