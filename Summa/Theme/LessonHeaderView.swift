import SwiftUI

/// Close button and, in the middle, the row of step diamonds. The top of every lesson screen.
struct LessonHeaderView: View {
    let onClose: () -> Void
    /// How many diamonds to show in the middle. Zero shows none.
    var stepCount = 0
    /// Zero-based index of the current step.
    var currentStep = 0
    /// True draws a line between the diamonds.
    var connected = false
    /// What VoiceOver reads for the diamonds.
    var stepLabel = ""

    var body: some View {
        HStack {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(Theme.text)
                    .frame(width: 14, height: 14)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("Close lesson")
            Spacer(minLength: 0)
            if stepCount > 0 {
                StepDiamondsView(count: stepCount, current: currentStep, connected: connected, label: stepLabel)
            }
            Spacer(minLength: 0)
            Color.clear
                .frame(width: 52, height: 44)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 12)
        .padding(.top, 6)
    }
}
