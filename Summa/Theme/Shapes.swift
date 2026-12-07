import SwiftUI

// Small drawn outlines used by the views. Each one only describes a path;
// the view that uses it chooses the color and the size.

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

extension Diamond: InsettableShape {
    func inset(by amount: CGFloat) -> some InsettableShape {
        return InsetDiamond(amount: amount)
    }
}

struct InsetDiamond: InsettableShape {
    var amount: CGFloat

    func path(in rect: CGRect) -> Path {
        // Insetting a diamond's stroke by `amount` moves each corner in by amount times root two.
        return Diamond().path(in: rect.insetBy(dx: amount * 1.414, dy: amount * 1.414))
    }

    func inset(by more: CGFloat) -> InsetDiamond {
        return InsetDiamond(amount: amount + more)
    }
}

/// The clearing in the tile pattern: a rectangle with two steps cut from each corner.
struct SteppedFrame: Shape {
    var step: CGFloat = 22

    func path(in rect: CGRect) -> Path {
        let s = step
        let points: [CGPoint] = [
            CGPoint(x: 2 * s, y: 0), CGPoint(x: rect.width - 2 * s, y: 0),
            CGPoint(x: rect.width - 2 * s, y: s), CGPoint(x: rect.width - s, y: s),
            CGPoint(x: rect.width - s, y: 2 * s), CGPoint(x: rect.width, y: 2 * s),
            CGPoint(x: rect.width, y: rect.height - 2 * s), CGPoint(x: rect.width - s, y: rect.height - 2 * s),
            CGPoint(x: rect.width - s, y: rect.height - s), CGPoint(x: rect.width - 2 * s, y: rect.height - s),
            CGPoint(x: rect.width - 2 * s, y: rect.height), CGPoint(x: 2 * s, y: rect.height),
            CGPoint(x: 2 * s, y: rect.height - s), CGPoint(x: s, y: rect.height - s),
            CGPoint(x: s, y: rect.height - 2 * s), CGPoint(x: 0, y: rect.height - 2 * s),
            CGPoint(x: 0, y: 2 * s), CGPoint(x: s, y: 2 * s),
            CGPoint(x: s, y: s), CGPoint(x: 2 * s, y: s),
        ]
        var path = Path()
        path.addLines(points.map { CGPoint(x: rect.minX + $0.x, y: rect.minY + $0.y) })
        path.closeSubpath()
        return path
    }
}
