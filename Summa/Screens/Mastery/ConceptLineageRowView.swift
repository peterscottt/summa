import SummaKit
import SwiftUI

/// "Builds on" or "Leads to", with a link to each concept.
struct ConceptLineageRowView: View {
    let title: String
    let concepts: [Concept]
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).summaLabel(tracking: 1.7)
            ForEach(concepts) { other in
                Button {
                    model.masteryConceptID = other.id
                } label: {
                    HStack(spacing: 10) {
                        ConceptDiamondView(level: model.masteryLevel(of: other.id)).frame(width: 14, height: 14)
                        Text(model.content.term(other.id)?.english.capitalizedFirst ?? other.id)
                            .font(Theme.serif(16, weight: .semibold))
                            .underline()
                            .foregroundStyle(Theme.green)
                    }
                    .frame(minHeight: 40)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("lineage-\(other.id)")
            }
        }
    }
}
