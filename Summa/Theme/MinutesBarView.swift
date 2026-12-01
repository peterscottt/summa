import SwiftUI

/// A bar with a green fill and a diamond handle, used to set minutes.
struct MinutesBarView: View {
    @Binding var minutes: Int
    var range: ClosedRange<Int> = 0...60
    var step = 5

    var body: some View {
        VStack(spacing: 6) {
            // GeometryReader is needed here: the diamond handle moves to a point along the bar, so the bar's width must be known.
            GeometryReader { proxy in
                let width = proxy.size.width
                let fraction = CGFloat(minutes - range.lowerBound) / CGFloat(range.upperBound - range.lowerBound)
                ZStack(alignment: .leading) {
                    Rectangle().strokeBorder(Theme.green, lineWidth: 1.5)
                        .background(alignment: .leading) {
                            Theme.green.frame(width: width * fraction)
                        }
                        .frame(height: 16)
                    Rectangle()
                        .fill(Theme.green)
                        .frame(width: 22, height: 22)
                        .overlay(Rectangle().strokeBorder(Theme.eggshell, lineWidth: 3))
                        .overlay(Rectangle().stroke(Theme.green, lineWidth: 1.5))
                        .rotationEffect(.degrees(45))
                        .offset(x: width * fraction - 11)
                }
                .frame(height: 44)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0).onChanged { value in
                        let raw = Double(value.location.x / max(1, width))
                        let span = Double(range.upperBound - range.lowerBound)
                        let stepped = (min(1, max(0, raw)) * span / Double(step)).rounded() * Double(step)
                        let next = range.lowerBound + Int(stepped)
                        if next != minutes { minutes = next }
                    }
                )
            }
            .frame(height: 44)
            HStack {
                Text("\(range.lowerBound)")
                Spacer()
                Text("\(range.upperBound)")
            }
            .font(Theme.serif(13))
            .foregroundStyle(Theme.quiet)
            .accessibilityHidden(true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityIdentifier("minutesBar")
        .accessibilityLabel("Minutes today")
        .accessibilityValue("\(minutes) minutes")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: minutes = min(range.upperBound, minutes + step)
            case .decrement: minutes = max(range.lowerBound, minutes - step)
            @unknown default: break
            }
        }
    }
}
