import SwiftUI

// MARK: Main button

/// The one 3D element in the app: a filled, square-cornered button with a dark
/// edge under it. Disabled, it becomes a flat outline.
struct MainButtonStyle: ButtonStyle {
    enum Kind {
        /// Green face, for light screens.
        case green
        /// Eggshell face, for the dark green screens.
        case eggshell
    }

    var kind: Kind = .green

    func makeBody(configuration: Configuration) -> some View {
        Face(kind: kind, configuration: configuration)
    }

    private struct Face: View {
        let kind: Kind
        let configuration: Configuration
        @Environment(\.isEnabled) private var isEnabled

        var body: some View {
            let pressed = configuration.isPressed
            configuration.label
                .font(Theme.display(22))
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .foregroundStyle(isEnabled ? ink : outline)
                .background {
                    if isEnabled {
                        RoundedRectangle(cornerRadius: 2).fill(face)
                    } else {
                        Rectangle().strokeBorder(outline, lineWidth: 1.5)
                    }
                }
                .offset(y: isEnabled && pressed ? 3 : 0)
                .background {
                    if isEnabled {
                        RoundedRectangle(cornerRadius: 2).fill(edge).offset(y: 3)
                    }
                }
                .padding(.bottom, 3)
                .contentShape(Rectangle())
                .animation(.easeOut(duration: 0.08), value: pressed)
        }

        private var face: Color {
            return kind == .green ? Theme.green : Theme.eggshell
        }
        private var ink: Color {
            return kind == .green ? Theme.eggshell : Theme.green
        }
        private var edge: Color {
            return kind == .green ? Theme.greenEdge : Theme.eggshellEdge
        }
        private var outline: Color {
            return kind == .green ? Theme.green : Theme.eggshell
        }
    }
}

// MARK: Pieces of the lesson pages

/// Close button, a centre slot, and minutes left. The top of every lesson screen.
struct LessonHeader<Center: View>: View {
    var minutesLeft: Int?
    let onClose: () -> Void
    @ViewBuilder var center: Center

    var body: some View {
        HStack {
            Button(action: onClose) {
                CloseShape()
                    .stroke(Theme.text, lineWidth: 1.8)
                    .frame(width: 14, height: 14)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("Close lesson")
            Spacer(minLength: 0)
            center
            Spacer(minLength: 0)
            Color.clear
                .frame(width: 52, height: 44)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 12)
        .padding(.top, 6)
    }
}

/// The pinned bottom of lesson and quiz screens: a progress line, then buttons.
struct PinnedBottom<Content: View>: View {
    let progress: Double
    let progressLabel: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 0) {
            ProgressLineView(value: progress, label: progressLabel)
            content
                .padding(.horizontal, Theme.pagePadding)
                .padding(.bottom, 14)
        }
        .background(Theme.eggshell)
    }
}

// MARK: Tile pattern

/// The four-petal tile pattern, drawn to fill whatever space it is given.
struct TilePattern: View {
    var color: Color = Theme.eggshell
    var tile: CGFloat = 44
    /// Where a tile's top-left corner should land, so the pattern can line up with a frame.
    var phase: CGPoint = .zero

    var body: some View {
        Canvas { context, size in
            let scale = tile / 44
            var petal = Path()
            petal.move(to: CGPoint(x: 22, y: 3))
            petal.addCurve(to: CGPoint(x: 22, y: 20), control1: CGPoint(x: 27, y: 9), control2: CGPoint(x: 27, y: 15))
            petal.addCurve(to: CGPoint(x: 22, y: 3), control1: CGPoint(x: 17, y: 15), control2: CGPoint(x: 17, y: 9))
            petal.closeSubpath()

            var unit = Path()
            for quarter in 0..<4 {
                let turn = CGAffineTransform(translationX: 22, y: 22)
                    .rotated(by: .pi / 2 * CGFloat(quarter))
                    .translatedBy(x: -22, y: -22)
                unit.addPath(petal.applying(turn))
            }
            unit.addEllipse(in: CGRect(x: 19.8, y: 19.8, width: 4.4, height: 4.4))
            // A diamond on the shared corner. One per tile is enough once tiled.
            unit.move(to: CGPoint(x: 0, y: -8))
            unit.addLine(to: CGPoint(x: 8, y: 0))
            unit.addLine(to: CGPoint(x: 0, y: 8))
            unit.addLine(to: CGPoint(x: -8, y: 0))
            unit.closeSubpath()

            let startX = phase.x.truncatingRemainder(dividingBy: tile) - tile
            let startY = phase.y.truncatingRemainder(dividingBy: tile) - tile
            let columns = Int(((size.width - startX) / tile).rounded(.up)) + 1
            let rows = Int(((size.height - startY) / tile).rounded(.up)) + 1
            for row in 0..<rows {
                for column in 0..<columns {
                    let move = CGAffineTransform(
                        translationX: startX + CGFloat(column) * tile, y: startY + CGFloat(row) * tile
                    )
                    .scaledBy(x: scale, y: scale)
                    context.fill(unit.applying(move), with: .color(color))
                }
            }
        }
        .accessibilityHidden(true)
    }
}

// MARK: Minutes bar

/// A bar with a green fill and a diamond handle, used to set minutes.
struct MinutesBar: View {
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
