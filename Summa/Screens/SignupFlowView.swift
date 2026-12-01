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
