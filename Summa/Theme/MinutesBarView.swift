import SwiftUI

/// A slider used to set minutes, in steps of 5.
struct MinutesBarView: View {
    @Binding var minutes: Double
    var range: ClosedRange<Int> = 0...60

    var body: some View {
        Slider(value: $minutes, in: Double(range.lowerBound)...Double(range.upperBound), step: 5)
            .tint(Theme.green)
            .accessibilityIdentifier("minutesBar")
            .accessibilityLabel("Minutes today")
    }
}
