import SummaKit
import SwiftUI

/// What this concept builds on, and what it leads to.
struct ConceptLineageView: View {
    let concept: Concept
    @Environment(AppModel.self) private var model

    var body: some View {
        let parents = concept.parentIDs.compactMap { model.content.concept($0) }
        let children = model.content.children(ofConcept: concept.id)
        if !parents.isEmpty || !children.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                if !parents.isEmpty {
                    ConceptLineageRowView(title: "Builds on", concepts: parents)
                }
                if !children.isEmpty {
                    ConceptLineageRowView(title: "Leads to", concepts: children)
                }
            }
        }
    }
}
