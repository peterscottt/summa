import SwiftUI

/// Solid for read, a dot inside for in progress, an outline for not started.
struct StatusDiamondView: View {
    let status: ReadStatus

    var body: some View {
        ZStack {
            switch status {
            case .read:
                Diamond().fill(Theme.green)
            case .inProgress:
                Diamond().stroke(Theme.green, lineWidth: 1.5).padding(1.2)
                Diamond().fill(Theme.green).padding(4.5)
            case .notRead:
                Diamond().stroke(Theme.faint, lineWidth: 1.5).padding(1.2)
            }
        }
        .frame(width: 14, height: 14)
        .accessibilityLabel(status.label)
    }
}
