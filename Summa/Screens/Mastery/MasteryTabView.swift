import SwiftUI

struct MasteryTabView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        if let id = model.masteryConceptID, let concept = model.content.concept(id) {
            ConceptView(concept: concept)
                .id(id)
        } else {
            MasteryTreeView()
        }
    }
}
