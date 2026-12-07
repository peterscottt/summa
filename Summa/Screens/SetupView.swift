import SwiftUI

/// Minutes and intention. Both start blank every day, and Begin stays locked
/// until both are set.
struct SetupView: View {
    /// Places the scroll view can jump to.
    private enum ScrollTarget: String {
        case intention = "intention"
    }

    @Environment(AppModel.self) private var model
    @State private var minutes = 0.0
    @State private var intention = ""
    @FocusState private var intentionFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            LessonHeaderView(onClose: model.closeSession)
            ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let article = model.currentArticle {
                        LocationLineView(parts: model.location(of: article))
                        Text(article.title)
                            .font(Theme.display(32))
                            .padding(.top, 6)
                            .accessibilityAddTraits(.isHeader)
                    }
                    SectionLabelView(title: "Time").padding(.top, 30)
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text("\(Int(minutes))")
                            .font(Theme.display(96))
                            .foregroundStyle(minutes == 0 ? Theme.quiet : Theme.text)
                            .contentTransition(.numericText())
                        Text("minutes").font(Theme.serif(18))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 8)
                    .accessibilityHidden(true)
                    MinutesBarView(minutes: $minutes)
                        .padding(.top, 8)
                    // A hint that shows only until the reader moves the slider.
                    if minutes == 0 {
                        Text("Slide to choose your minutes")
                            .font(Theme.serif(15))
                            .foregroundStyle(Theme.quiet)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 10)
                    }
                    Text("Your goal is \(model.minutesPerDay) minutes a day")
                        .font(Theme.serif(15))
                        .foregroundStyle(Theme.quiet)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 10)
                        .accessibilityIdentifier("paceGoal")
                    SectionLabelView(title: "Intention").padding(.top, 30)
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
                    .id(ScrollTarget.intention.rawValue)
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
                    withAnimation { proxy.scrollTo(ScrollTarget.intention.rawValue, anchor: .bottom) }
                }
            }
            }
            Button {
                intentionFocused = false
                model.begin(minutes: Int(minutes),intention: intention)
            } label: {
                ArrowLabelView(title: "Begin")
            }
            .buttonStyle(.glassProminent)
            .buttonSizing(.flexible)
            .controlSize(.large)
            .font(Theme.display(22))
            .tint(Theme.green)
            .foregroundStyle(Theme.eggshell)
            .disabled(!canBegin)
            .accessibilityIdentifier(AccessibilityID.primaryButton.rawValue)
            .padding(.top, 12)
            .padding(.horizontal, Theme.pagePadding)
            .padding(.bottom, 14)
        }
        .foregroundStyle(Theme.text)
        .animation(.snappy(duration: 0.15), value: minutes)
    }

    private var canBegin: Bool {
        return SessionEngine.canStart(minutes: Int(minutes),intention: intention)
    }
}
