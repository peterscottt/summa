import SwiftUI

/// A round window holding the streak number.
struct StreakWindowView: View {
    let count: Int

    var body: some View {
        ZStack {
            Canvas { context, size in
                let scale = min(size.width, size.height) / 260
                context.scaleBy(x: scale, y: scale)
                func circle(_ radius: CGFloat) -> Path {
                    return Path(ellipseIn: CGRect(x: 130 - radius, y: 130 - radius, width: radius * 2, height: radius * 2))
                }
                let ink = GraphicsContext.Shading.color(Theme.eggshell)
                context.stroke(circle(126), with: ink, lineWidth: 2.5)
                context.stroke(
                    circle(115), with: ink,
                    style: StrokeStyle(lineWidth: 6, lineCap: .round, dash: [0.1, 30.01])
                )
                let square = Path(CGRect(x: 56, y: 56, width: 148, height: 148))
                context.stroke(square, with: ink, lineWidth: 1.25)
                let turned = square.applying(
                    CGAffineTransform(translationX: 130, y: 130).rotated(by: .pi / 4).translatedBy(x: -130, y: -130)
                )
                context.stroke(turned, with: ink, lineWidth: 1.25)
                context.fill(circle(74), with: .color(Theme.green))
                context.stroke(circle(74), with: ink, lineWidth: 2)
            }
            Text("\(count)")
                .font(Theme.display(88))
                .minimumScaleFactor(0.5)
                .lineLimit(1)
                .frame(maxWidth: 120)
        }
        .accessibilityElement()
        .accessibilityLabel("\(count) day streak")
    }
}
