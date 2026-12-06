import SwiftUI

/// A slider used to set minutes, in steps of 5.
struct MinutesBarView: View {
    @Binding var minutes: Double
    var range: ClosedRange<Int> = 0...60

    var body: some View {
        VStack(spacing: 6) {
            Slider(value: $minutes, in: Double(range.lowerBound)...Double(range.upperBound), step: 5)
                .tint(Theme.green)
                .accessibilityIdentifier("minutesBar")
                .accessibilityLabel("Minutes today")
            // The lowest and highest number of minutes, under the two ends of the slider.
            HStack {
                Text("\(range.lowerBound)")
                Spacer()
                Text("\(range.upperBound)")
            }
            .font(Theme.serif(13))
            .foregroundStyle(Theme.quiet)
            // VoiceOver already reads the slider's value, so it skips these two numbers.
            .accessibilityHidden(true)
        }
    }
}
