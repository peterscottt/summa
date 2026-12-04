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

/// Line icons from the designs, drawn in a 22-point box.
struct TabIcon: Shape {
    let tab: AppTab

    func path(in rect: CGRect) -> Path {
        var path = Path()
        func circle(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) {
            path.addEllipse(in: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
        }
        func diamond(_ x: CGFloat, _ y: CGFloat) {
            path.move(to: CGPoint(x: x, y: y - 4))
            path.addLine(to: CGPoint(x: x + 4, y: y))
            path.addLine(to: CGPoint(x: x, y: y + 4))
            path.addLine(to: CGPoint(x: x - 4, y: y))
            path.closeSubpath()
        }
        switch tab {
        case .map:
            circle(11, 11, 9.5)
            circle(11, 7.4, 3.4)
            circle(7.9, 12.8, 3.4)
            circle(14.1, 12.8, 3.4)
        case .book:
            path.move(to: CGPoint(x: 11, y: 5))
            path.addCurve(to: CGPoint(x: 2, y: 4), control1: CGPoint(x: 8, y: 3), control2: CGPoint(x: 4.5, y: 3))
            path.addLine(to: CGPoint(x: 2, y: 18))
            path.addCurve(to: CGPoint(x: 11, y: 19), control1: CGPoint(x: 4.5, y: 17), control2: CGPoint(x: 8, y: 17))
            path.addCurve(to: CGPoint(x: 20, y: 18), control1: CGPoint(x: 14, y: 17), control2: CGPoint(x: 17.5, y: 17))
            path.addLine(to: CGPoint(x: 20, y: 4))
            path.addCurve(to: CGPoint(x: 11, y: 5), control1: CGPoint(x: 17.5, y: 3), control2: CGPoint(x: 14, y: 3))
            path.closeSubpath()
            path.move(to: CGPoint(x: 11, y: 5))
            path.addLine(to: CGPoint(x: 11, y: 19))
        case .mastery:
            diamond(11, 6)
            diamond(5, 16)
            diamond(17, 16)
            path.move(to: CGPoint(x: 8, y: 9))
            path.addLine(to: CGPoint(x: 6, y: 13))
            path.move(to: CGPoint(x: 14, y: 9))
            path.addLine(to: CGPoint(x: 16, y: 13))
        }
        let scale = min(rect.width, rect.height) / 22
        return path.applying(CGAffineTransform(scaleX: scale, y: scale))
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
