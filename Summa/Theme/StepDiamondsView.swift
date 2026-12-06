import SwiftUI

/// A row of diamonds at the top of a flow. Filled means done or current.
struct StepDiamondsView: View {
    let count: Int
    /// Zero-based index of the current step.
    let current: Int
    var connected = false
    var label: String

    var body: some View {
        HStack(spacing: connected ? 0 : 10) {
            ForEach(0..<count, id: \.self) { index in
                if connected && index > 0 {
                    Rectangle().fill(Theme.green).frame(width: 28, height: 1.5).padding(.horizontal, 10)
                }
                if index <= current {
                    Diamond().fill(Theme.green).frame(width: 14, height: 14)
                } else {
                    Diamond().stroke(Theme.green, lineWidth: 1.5).frame(width: 11.6, height: 11.6)
                        .frame(width: 14, height: 14)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
    }
}
