import SwiftUI

/// A rose window with one lobe per article of a question. Read lobes are solid,
/// today's lobe has a double ring, and the rest are thin outlines. Works for
/// any number of articles.
struct RoseWindowView: View {
    let count: Int
    let read: Set<Int>
    /// Article number that is up next, if any.
    let today: Int?
    var ink: Color = Theme.eggshell
    var ground: Color = Theme.green
    var showsNumerals = true

    var body: some View {
        Canvas { context, size in
            // Drawn in a 320-unit square, as in the design.
            let scale = min(size.width, size.height) / 320
            context.scaleBy(x: scale, y: scale)
            let centre = CGPoint(x: 160, y: 160)

            func circle(_ radius: CGFloat, at point: CGPoint = centre) -> Path {
                return Path(ellipseIn: CGRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2))
            }

            context.stroke(circle(152), with: .color(ink), lineWidth: 3)
            context.stroke(
                circle(139), with: .color(ink),
                style: StrokeStyle(lineWidth: 8, lineCap: .round, dash: [0.1, 36.29])
            )
            context.stroke(circle(127), with: .color(ink), lineWidth: 1.4)

            let lobes = max(1, count)
            let sine = lobes == 1 ? 0 : sin(.pi / CGFloat(lobes))
            let distance = lobes == 1 ? 0 : 127 / (1 + sine) - 2
            let radius = lobes == 1 ? 100 : distance * sine

            // Tracery: a spoke through each gap between lobes.
            if lobes > 1 {
                var spokes = Path()
                for index in 0..<lobes {
                    let angle = -CGFloat.pi / 2 + (CGFloat(index) + 0.5) * 2 * .pi / CGFloat(lobes)
                    spokes.move(to: centre)
                    spokes.addLine(to: CGPoint(x: centre.x + 127 * cos(angle), y: centre.y + 127 * sin(angle)))
                }
                context.stroke(spokes, with: .color(ink), lineWidth: 1.4)
            }

            for index in 0..<lobes {
                let number = index + 1
                let angle = -CGFloat.pi / 2 + CGFloat(index) * 2 * .pi / CGFloat(lobes)
                let point = CGPoint(x: centre.x + distance * cos(angle), y: centre.y + distance * sin(angle))
                let isRead = read.contains(number)
                let isToday = today == number && !isRead
                let gap = max(2, radius * 0.085)

                context.fill(circle(radius, at: point), with: .color(isRead ? ink : ground))
                context.stroke(circle(radius, at: point), with: .color(ground), lineWidth: gap)
                if isToday {
                    context.stroke(circle(radius - gap * 0.8, at: point), with: .color(ink), lineWidth: max(2, radius * 0.07))
                    context.stroke(circle(radius * 0.78, at: point), with: .color(ink), lineWidth: 1.4)
                } else if !isRead {
                    context.stroke(circle(radius - gap * 0.8, at: point), with: .color(ink), lineWidth: 1.4)
                }

                if showsNumerals {
                    let numeral = Text(Roman.numeral(number))
                        .font(Theme.display(max(12, radius * 0.7)))
                        .foregroundStyle(isRead ? ground : ink)
                    context.draw(numeral, at: CGPoint(x: point.x, y: point.y + radius * 0.04))
                }
            }

            context.fill(circle(19), with: .color(ground))
            context.stroke(circle(19), with: .color(ink), lineWidth: 2.5)
            var diamond = Path()
            diamond.move(to: CGPoint(x: 160, y: 149))
            diamond.addLine(to: CGPoint(x: 171, y: 160))
            diamond.addLine(to: CGPoint(x: 160, y: 171))
            diamond.addLine(to: CGPoint(x: 149, y: 160))
            diamond.closeSubpath()
            context.fill(diamond, with: .color(ink))
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement()
        .accessibilityLabel(label)
    }

    private var label: String {
        var parts = ["Rose window with \(count) articles."]
        parts.append(read.isEmpty ? "None read yet." : "\(read.count) read.")
        if let today, !read.contains(today) {
            parts.append("Article \(today) is next.")
        }
        return parts.joined(separator: " ")
    }
}
