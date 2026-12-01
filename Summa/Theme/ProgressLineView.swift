import SwiftUI

/// A thin line showing how far through something the reader is.
struct ProgressLineView: View {
    /// 0 to 1.
    let value: Double
    var label: String

    var body: some View {
        ZStack(alignment: .leading) {
            Theme.track
            // Stretch the green from the left edge to the part that is done.
            Theme.green.scaleEffect(x: min(1, max(0, value)), anchor: .leading)
        }
        .frame(height: 4)
        .accessibilityElement()
        .accessibilityLabel(label)
        .accessibilityValue("\(Int((min(1, max(0, value)) * 100).rounded())) percent")
    }
}
