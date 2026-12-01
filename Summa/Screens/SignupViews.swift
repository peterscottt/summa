import SummaKit
import SwiftUI

/// First launch: welcome, then set a pace. No sign-in.
struct SignupFlowView: View {
    @Environment(AppModel.self) private var model
    @State private var showingPace = false

    var body: some View {
        ZStack {
            if showingPace {
                PaceView(
                    title: "How long each day?",
                    buttonTitle: "Start reading",
                    initialMinutes: 15,
                    onBack: { showingPace = false },
                    onDone: { minutes in model.finishSignup(minutesPerDay: minutes) }
                )
                .transition(.move(edge: .trailing))
            } else {
                WelcomeView { showingPace = true }
                    .transition(.move(edge: .leading))
            }
        }
        .animation(.easeInOut(duration: 0.25), value: showingPace)
    }
}

struct WelcomeView: View {
    let onStart: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            TilePatternView(tile: 44).frame(height: 44).clipped()
            Spacer(minLength: 20)
            RoseWindow(count: 3, read: [], today: nil, showsNumerals: false)
                .frame(width: 220, height: 220)
                .accessibilityHidden(true)
            Text("The Summa\nTheologiae")
                .font(Theme.display(58))
                .multilineTextAlignment(.center)
                .lineSpacing(-4)
                .minimumScaleFactor(0.7)
                .padding(.top, 36)
                .padding(.horizontal, Theme.pagePadding)
                .accessibilityAddTraits(.isHeader)
            Text("Read Aquinas a little each day.")
                .font(Theme.serif(18))
                .padding(.top, 14)
            Spacer(minLength: 20)
            Button("Begin", action: onStart)
                .buttonStyle(MainButtonStyle(kind: .eggshell))
                .accessibilityIdentifier("welcomeBegin")
                .padding(.horizontal, Theme.pagePadding)
                .padding(.bottom, 18)
            TilePatternView(tile: 44).frame(height: 44).clipped()
        }
        .foregroundStyle(Theme.eggshell)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.green.ignoresSafeArea())
    }
}

/// Drag one bar to pick minutes a day. Used at signup and from Settings.
struct PaceView: View {
    @Environment(AppModel.self) private var model
    let title: String
    let buttonTitle: String
    let initialMinutes: Int
    let onBack: () -> Void
    let onDone: (Int) -> Void

    @State private var minutes = 15

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button(action: onBack) {
                    Chevron(pointsLeft: true)
                        .stroke(Theme.green, style: StrokeStyle(lineWidth: 1.8))
                        .frame(width: 7, height: 12)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Back")
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.top, 6)
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(Theme.display(44))
                    .padding(.top, 20)
                    .accessibilityAddTraits(.isHeader)
                VStack(spacing: 2) {
                    Text("\(minutes)")
                        .font(Theme.display(112))
                        .foregroundStyle(Theme.green)
                        .contentTransition(.numericText())
                        .accessibilityIdentifier("paceMinutes")
                    Text("minutes a day").font(Theme.serif(18))
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 28)
                .accessibilityElement(children: .combine)
                MinutesBarView(minutes: $minutes, range: 5...60)
                    .padding(.top, 22)
                SectionLabelView(title: "Time to finish").padding(.top, 28)
                Text(model.finishEstimate(minutesPerDay: minutes))
                    .font(Theme.display(38))
                    .frame(maxWidth: .infinity)
                    .padding(.top, 16)
                    .accessibilityIdentifier("finishEstimate")
            }
            .padding(.horizontal, Theme.pagePadding)
            Spacer(minLength: 12)
            Text("You set your minutes again each day.")
                .font(Theme.serif(14))
                .foregroundStyle(Theme.quiet)
                .padding(.bottom, 14)
            Button {
                onDone(minutes)
            } label: {
                ArrowLabelView(title: buttonTitle)
            }
            .buttonStyle(MainButtonStyle())
            .accessibilityIdentifier("paceDone")
            .padding(.horizontal, Theme.pagePadding)
            .padding(.bottom, 14)
        }
        .foregroundStyle(Theme.text)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.eggshell.ignoresSafeArea())
        .animation(.snappy(duration: 0.15), value: minutes)
        .onAppear { minutes = initialMinutes }
    }
}
