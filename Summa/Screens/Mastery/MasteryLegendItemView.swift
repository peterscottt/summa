import SummaKit
import SwiftUI

/// One entry in the legend: a diamond and its name.
struct MasteryLegendItemView: View {
    let title: String
    let level: MasteryLevel

    var body: some View {
        HStack(spacing: 6) {
            ConceptDiamondView(level: level).frame(width: 12, height: 12)
            Text(title)
        }
        .dynamicTypeSize(...DynamicTypeSize.large)
    }
}
