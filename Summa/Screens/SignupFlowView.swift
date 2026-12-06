import SwiftUI

/// First launch: a display name, welcome, then set a pace.
struct SignupFlowView: View {
    @Environment(AppModel.self) private var model
    @State private var showingPace = false

    var body: some View {
        ZStack {
            if model.needsName {
                DisplayNameView()
                    .transition(.opacity)
            } else if showingPace {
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
        .animation(.easeInOut(duration: 0.25), value: model.needsName)
    }
}
