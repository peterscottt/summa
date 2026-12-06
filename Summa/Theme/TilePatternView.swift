import SwiftUI

/// The four-petal tile pattern, drawn to fill whatever space it is given.
struct TilePatternView: View {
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
