import SwiftUI

/// The wall drawing, in the design's 342 by 470 box.
struct CathedralWallView: View {
    /// True once every article of the current treatise is read.
    let currentIsDone: Bool

    private struct Row {
        let label: String
        let count: Int
        let width: CGFloat
        let firstX: CGFloat
        let step: CGFloat
        let y: CGFloat
    }

    // Top to bottom, as drawn: Part III has 7 treatises, II-II 9, I-II 9, I 8.
    private let rows = [
        Row(label: "PART III", count: 7, width: 22, firstX: 79, step: 27, y: 99),
        Row(label: "PART II-II", count: 9, width: 26, firstX: 26, step: 33, y: 194),
        Row(label: "PART I-II", count: 9, width: 26, firstX: 26, step: 33, y: 289),
        Row(label: "PART I", count: 8, width: 30, firstX: 23, step: 38, y: 384),
    ]
    /// The Treatise on Happiness opens Part I-II.
    private let currentRow = 2
    private let currentSlot = 0

    var body: some View {
        Canvas { context, size in
            let scale = min(size.width / 342, size.height / 470)
            context.scaleBy(x: scale, y: scale)
            let ink = GraphicsContext.Shading.color(Theme.text)

            var outer = Path()
            outer.move(to: CGPoint(x: 1, y: 469))
            outer.addLine(to: CGPoint(x: 1, y: 190))
            outer.addQuadCurve(to: CGPoint(x: 171, y: 6), control: CGPoint(x: 30, y: 60))
            outer.addQuadCurve(to: CGPoint(x: 341, y: 190), control: CGPoint(x: 312, y: 60))
            outer.addLine(to: CGPoint(x: 341, y: 469))
            outer.closeSubpath()
            context.stroke(outer, with: ink, lineWidth: 3)

            var inner = Path()
            inner.move(to: CGPoint(x: 11, y: 469))
            inner.addLine(to: CGPoint(x: 11, y: 193))
            inner.addQuadCurve(to: CGPoint(x: 171, y: 24), control: CGPoint(x: 38, y: 72))
            inner.addQuadCurve(to: CGPoint(x: 331, y: 193), control: CGPoint(x: 304, y: 72))
            inner.addLine(to: CGPoint(x: 331, y: 469))
            context.stroke(inner, with: ink, lineWidth: 1)

            context.stroke(Path(ellipseIn: CGRect(x: 156, y: 41, width: 30, height: 30)), with: ink, lineWidth: 1.5)
            var star = Path()
            let starPoints: [CGPoint] = [
                CGPoint(x: 171, y: 43), CGPoint(x: 174.5, y: 52.5), CGPoint(x: 184, y: 56), CGPoint(x: 174.5, y: 59.5),
                CGPoint(x: 171, y: 69), CGPoint(x: 167.5, y: 59.5), CGPoint(x: 158, y: 56), CGPoint(x: 167.5, y: 52.5),
            ]
            star.addLines(starPoints)
            star.closeSubpath()
            context.stroke(star, with: ink, lineWidth: 1.25)

            for rowIndex in 0..<rows.count {
                let row = rows[rowIndex]
                let label = Text(row.label)
                    .font(Theme.serif(11, weight: .semibold))
                    .tracking(1.5)
                    .foregroundStyle(Theme.green)
                context.draw(label, at: CGPoint(x: 171, y: row.y - 10))
                for slot in 0..<row.count {
                    let x = row.firstX + CGFloat(slot) * row.step
                    let window = Self.window(width: row.width).offsetBy(dx: x, dy: row.y)
                    if rowIndex == currentRow && slot == currentSlot {
                        if currentIsDone {
                            context.fill(window, with: .color(Color(hex: 0xF4B942)))
                            context.stroke(window, with: ink, lineWidth: 1.5)
                        } else {
                            context.fill(window, with: .color(Theme.green))
                            context.stroke(window, with: .color(Theme.green), lineWidth: 3)
                            var cross = Path()
                            cross.move(to: CGPoint(x: x + row.width / 2, y: row.y + 11))
                            cross.addLine(to: CGPoint(x: x + row.width / 2, y: row.y + 70))
                            cross.move(to: CGPoint(x: x + 4, y: row.y + 33))
                            cross.addLine(to: CGPoint(x: x + row.width - 4, y: row.y + 33))
                            context.stroke(cross, with: .color(Theme.eggshell), lineWidth: 1.5)
                        }
                    } else {
                        context.stroke(window, with: ink, lineWidth: 1.25)
                    }
                }
            }
        }
        .accessibilityElement()
        .accessibilityLabel(
            "Cathedral wall with one window for each treatise. The Treatise on Happiness, in Part I-II, is "
                + (currentIsDone ? "read." : "the one you are reading.") + " The other windows are not open yet."
        )
    }

    /// A pointed-arch window 76 units tall.
    private static func window(width: CGFloat) -> Path {
        let shoulder = width * 0.58
        var path = Path()
        path.move(to: CGPoint(x: 0, y: 76))
        path.addLine(to: CGPoint(x: 0, y: shoulder))
        path.addQuadCurve(to: CGPoint(x: width / 2, y: 0), control: CGPoint(x: 0, y: shoulder * 0.3))
        path.addQuadCurve(to: CGPoint(x: width, y: shoulder), control: CGPoint(x: width, y: shoulder * 0.3))
        path.addLine(to: CGPoint(x: width, y: 76))
        path.closeSubpath()
        return path
    }
}
