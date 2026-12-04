import SwiftUI

/// One branch of concepts at a time, laid out as a fan with the root at the bottom.
struct MasteryTreeView: View {
    @Environment(AppModel.self) private var model
    @State private var branch: String?
    @State private var selected: String?

    var body: some View {
        let all = model.content.bundle.concepts
        let met = all.filter { model.masteryLevel(of: $0.id) >= .met }.count
        let mastered = all.filter { model.masteryLevel(of: $0.id) == .mastered }.count
        let concepts = currentBranch.map { model.content.concepts(inBranch: $0) } ?? []
        let picked = concepts.first { $0.id == selected } ?? concepts.first
        VStack(spacing: 0) {
            TilePatternView(color: Theme.green, tile: 22).frame(height: 22).clipped()
            Text("Mastery")
                .font(Theme.display(34))
                .padding(.top, 16)
                .accessibilityAddTraits(.isHeader)
            Text("\(met) \(met == 1 ? "concept" : "concepts") met · \(mastered) mastered")
                .font(Theme.serif(14))
                .foregroundStyle(Theme.quiet)
                .padding(.top, 4)
                .accessibilityIdentifier("masterySummary")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(model.content.branches, id: \.self) { name in
                        let isOn = name == currentBranch
                        Button(name) {
                            branch = name
                            selected = nil
                        }
                        .font(Theme.serif(14, weight: .semibold))
                        .foregroundStyle(isOn ? Theme.eggshell : Theme.green)
                        .padding(.horizontal, 16)
                        .frame(height: 44)
                        .background(isOn ? Theme.green : Color.clear)
                        .overlay(Rectangle().strokeBorder(Theme.green, lineWidth: 1.5))
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(isOn ? .isSelected : [])
                    }
                }
                .padding(.horizontal, Theme.pagePadding)
            }
            .padding(.top, 14)

            SkillTreeView(concepts: concepts, selected: picked?.id) { id in selected = id }
                .aspectRatio(342.0 / 430.0, contentMode: .fit)
                .padding(.horizontal, Theme.pagePadding)
                .padding(.top, 6)
                .layoutPriority(-1)

            // What each diamond on the tree means.
            HStack {
                MasteryLegendItemView(title: "Mastered", level: .mastered)
                Spacer()
                MasteryLegendItemView(title: "Learning", level: .learning)
                Spacer()
                MasteryLegendItemView(title: "Met", level: .met)
                Spacer()
                MasteryLegendItemView(title: "Locked", level: .locked)
            }
            .font(Theme.serif(12))
            .accessibilityHidden(true)
            .padding(.horizontal, Theme.pagePadding)
            if let picked, let term = model.content.term(picked.id) {
                Button {
                    model.masteryConceptID = picked.id
                } label: {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(term.english.capitalizedFirst).font(Theme.display(22))
                            Text(model.masterySummary(of: picked.id))
                                .font(Theme.serif(13))
                                .foregroundStyle(Theme.quiet)
                                .multilineTextAlignment(.leading)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").resizable().scaledToFit().accessibilityHidden(true).foregroundStyle(Theme.green).frame(width: 7, height: 12)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .frame(minHeight: 64)
                    .background(Theme.lightEggshell)
                    .overlay(Rectangle().strokeBorder(Theme.green, lineWidth: 1.5))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("conceptCard")
                .padding(.horizontal, Theme.pagePadding)
                .padding(.top, 12)
                .padding(.bottom, 10)
            }
            Spacer(minLength: 0)
            SummaTabBarView()
        }
        .foregroundStyle(Theme.text)
        .background(Theme.eggshell.ignoresSafeArea())
    }

    private var currentBranch: String? {
        return branch ?? model.content.branches.first
    }
}
