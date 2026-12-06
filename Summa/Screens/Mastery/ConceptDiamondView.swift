import SummaKit
import SwiftUI

/// A concept's diamond in one of the four states.
struct ConceptDiamondView: View {
    let level: MasteryLevel

    var body: some View {
        ZStack {
            switch level {
            case .mastered:
                Diamond().fill(Theme.green)
            case .learning:
                Diamond().fill(Theme.lightEggshell)
                Diamond().strokeBorder(Theme.green, lineWidth: 1.5)
                Diamond().fill(Theme.green).scaleEffect(0.45)
            case .met:
                Diamond().fill(Theme.lightEggshell)
                Diamond().strokeBorder(Theme.green, lineWidth: 1.5)
            case .locked:
                Diamond().strokeBorder(Theme.faint, style: StrokeStyle(lineWidth: 1.5, dash: [3, 2.5]))
            }
        }
    }
}
