import SwiftUI

/// The treatise's window, with one pane per question. A pane fills in when its
/// question is done, and is half filled while it is in progress.
struct TreatiseWindowView: View {
    let statuses: [ReadStatus]

    var body: some View {
        Canvas { context, size in
            context.scaleBy(x: size.width / 64, y: size.height / 104)
            var arch = Path()
            arch.move(to: CGPoint(x: 2, y: 102))
            arch.addLine(to: CGPoint(x: 2, y: 36))
            arch.addCurve(to: CGPoint(x: 32, y: 3), control1: CGPoint(x: 2, y: 20), control2: CGPoint(x: 16, y: 9))
            arch.addCurve(to: CGPoint(x: 62, y: 36), control1: CGPoint(x: 48, y: 9), control2: CGPoint(x: 62, y: 20))
            arch.addLine(to: CGPoint(x: 62, y: 102))
            arch.closeSubpath()
            context.fill(arch, with: .color(Theme.lightEggshell))

            let count = max(1, statuses.count)
            let columns = min(5, count)
            let rows = Int((Double(count) / Double(columns)).rounded(.up))
            let paneWidth = 60.0 / CGFloat(columns)
            let paneHeight = 99.0 / CGFloat(rows)
            var panes = context
            panes.clip(to: arch)
            var lines = Path()
            for index in 0..<statuses.count {
                let status = statuses[index]
                // Panes fill from the bottom row up, left to right.
                let row = rows - 1 - index / columns
                let column = index % columns
                let rect = CGRect(
                    x: 2 + CGFloat(column) * paneWidth, y: 3 + CGFloat(row) * paneHeight,
                    width: paneWidth, height: paneHeight
                )
                switch status {
                case .read: panes.fill(Path(rect), with: .color(Theme.green))
                case .inProgress: panes.fill(Path(rect), with: .color(Theme.green.opacity(0.35)))
                case .notRead: break
                }
            }
            for column in 1..<columns {
                lines.move(to: CGPoint(x: 2 + CGFloat(column) * paneWidth, y: 0))
                lines.addLine(to: CGPoint(x: 2 + CGFloat(column) * paneWidth, y: 104))
            }
            for row in 1..<max(rows, 1) {
                lines.move(to: CGPoint(x: 0, y: 3 + CGFloat(row) * paneHeight))
                lines.addLine(to: CGPoint(x: 64, y: 3 + CGFloat(row) * paneHeight))
            }
            panes.stroke(lines, with: .color(Theme.green), lineWidth: 1)
            context.stroke(arch, with: .color(Theme.green), style: StrokeStyle(lineWidth: 2.5, lineJoin: .round))
        }
        .accessibilityElement()
        .accessibilityLabel(
            "This treatise's window, with one pane for each of its \(statuses.count) questions. "
                + "\(statuses.filter { $0 == .read }.count) are read."
        )
    }
}
