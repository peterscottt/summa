import SwiftUI

// MARK: Diamond

/// A square standing on its corner. The app's basic mark.
struct Diamond: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        path.closeSubpath()
        return path
    }
}

// MARK: Labels

/// A small green uppercase label with a thin green line running to the right.
struct SectionLabel: View {
    let title: String
    var trailing: String?

    var body: some View {
        HStack(spacing: 12) {
            Text(title).summaLabel()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Rectangle().fill(Theme.green).frame(height: 1)
            if let trailing {
                Text(trailing)
                    .font(Theme.serif(13))
                    .foregroundStyle(Theme.quiet)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// "Part I-II ◆ Question 1 ◆ Article 2" in green uppercase.
struct LocationLine: View {
    let parts: [String]
    var color: Color = Theme.green

    var body: some View {
        HStack(spacing: 9) {
            ForEach(Array(parts.enumerated()), id: \.offset) { index, part in
                if index > 0 {
                    Diamond().fill(color).frame(width: 7, height: 7)
                }
                Text(part).summaLabel(color: color)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(parts.joined(separator: ", "))
    }
}

/// A row of diamonds at the top of a flow. Filled means done or current.
struct StepDiamonds: View {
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

        private var face: Color { kind == .green ? Theme.green : Theme.eggshell }
        private var ink: Color { kind == .green ? Theme.eggshell : Theme.green }
        private var edge: Color { kind == .green ? Theme.greenEdge : Theme.eggshellEdge }
        private var outline: Color { kind == .green ? Theme.green : Theme.eggshell }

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
    }
}

/// Label for a main button with the small arrow the designs use.
struct ArrowLabel: View {
    let title: String

    var body: some View {
        HStack(spacing: 10) {
            Text(title)
            ArrowShape()
                .stroke(style: StrokeStyle(lineWidth: 1.8))
                .frame(width: 18, height: 14)
        }
    }
}

private struct ArrowShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX - 2, y: rect.midY))
        path.move(to: CGPoint(x: rect.maxX - 8, y: rect.minY + 1))
        path.addLine(to: CGPoint(x: rect.maxX - 2, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX - 8, y: rect.maxY - 1))
        return path
    }
}

// MARK: Pieces of the lesson pages

/// A thin line showing how far through something the reader is.
struct ProgressLine: View {
    /// 0 to 1.
    let value: Double
    var label: String

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Theme.track
                Theme.green.frame(width: proxy.size.width * min(1, max(0, value)))
            }
        }
        .frame(height: 4)
        .accessibilityElement()
        .accessibilityLabel(label)
        .accessibilityValue("\(Int((min(1, max(0, value)) * 100).rounded())) percent")
    }
}

/// A green rule down the left with quoted text in italics. Only for quoted text.
struct PullQuote: View {
    var label: String?
    let text: AttributedString
    var source: String?
    var size: CGFloat = 18

    var body: some View {
        HStack(alignment: .top, spacing: 13) {
            Rectangle().fill(Theme.green).frame(width: 3)
            VStack(alignment: .leading, spacing: 5) {
                if let label {
                    Text(label).summaLabel(tracking: 1.7)
                }
                Text(text)
                    .font(Theme.serif(size))
                    .italic()
                    .lineSpacing(5)
                    .foregroundStyle(Theme.text)
                if let source {
                    Text(source)
                        .font(Theme.serif(13))
                        .foregroundStyle(Theme.quiet)
                }
            }
            .padding(.vertical, 2)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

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
            Group {
                if let minutesLeft {
                    Text("\(minutesLeft) min")
                        .font(Theme.serif(13, weight: .semibold))
                        .dynamicTypeSize(...DynamicTypeSize.large)
                        .foregroundStyle(Theme.quiet)
                        .accessibilityLabel("\(minutesLeft) minutes left today")
                        .accessibilityIdentifier("minutesLeft")
                }
            }
            .frame(width: 52, height: 44)
        }
        .padding(.horizontal, 12)
        .padding(.top, 6)
    }
}

private struct CloseShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.move(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        return path
    }
}

/// The pinned bottom of lesson and quiz screens: a progress line, then buttons.
struct PinnedBottom<Content: View>: View {
    let progress: Double
    let progressLabel: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 0) {
            ProgressLine(value: progress, label: progressLabel)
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
