import SummaKit
import SwiftUI

struct MasteryTab: View {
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

// MARK: The skill tree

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
            TilePattern(color: Theme.green, tile: 22).frame(height: 22).clipped()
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

            SkillTree(concepts: concepts, selected: picked?.id) { id in selected = id }
                .aspectRatio(342.0 / 430.0, contentMode: .fit)
                .padding(.horizontal, Theme.pagePadding)
                .padding(.top, 6)
                .layoutPriority(-1)

            legend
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
                        Chevron().stroke(Theme.green, style: StrokeStyle(lineWidth: 1.8)).frame(width: 7, height: 12)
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
            SummaTabBar()
        }
        .foregroundStyle(Theme.text)
        .background(Theme.eggshell.ignoresSafeArea())
    }

    private var currentBranch: String? {
        return branch ?? model.content.branches.first
    }

    private var legend: some View {
        HStack {
            legendItem("Mastered", .mastered)
            Spacer()
            legendItem("Learning", .learning)
            Spacer()
            legendItem("Met", .met)
            Spacer()
            legendItem("Locked", .locked)
        }
        .font(Theme.serif(12))
        .accessibilityHidden(true)
    }

    private func legendItem(_ title: String, _ level: MasteryLevel) -> some View {
        HStack(spacing: 6) {
            ConceptDiamond(level: level).frame(width: 12, height: 12)
            Text(title)
        }
        .dynamicTypeSize(...DynamicTypeSize.large)
    }
}

/// A concept's diamond in one of the four states.
struct ConceptDiamond: View {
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

extension Diamond: InsettableShape {
    func inset(by amount: CGFloat) -> some InsettableShape {
        return InsetDiamond(amount: amount)
    }
}

private struct InsetDiamond: InsettableShape {
    var amount: CGFloat

    func path(in rect: CGRect) -> Path {
        // Insetting a diamond's stroke by `amount` moves each corner in by amount times root two.
        return Diamond().path(in: rect.insetBy(dx: amount * 1.414, dy: amount * 1.414))
    }

    func inset(by more: CGFloat) -> InsetDiamond {
        return InsetDiamond(amount: amount + more)
    }
}

/// The fan drawing, in the design's 342 by 430 box.
private struct SkillTree: View {
    @Environment(AppModel.self) private var model
    let concepts: [Concept]
    let selected: String?
    let onSelect: (String) -> Void

    private static let root = CGPoint(x: 171, y: 362)
    private static let radii: [CGFloat] = [0, 100, 190, 280]

    var body: some View {
        let layout = Mastery.layout(concepts)
        // GeometryReader is needed here: the tree is drawn at a fixed size and scaled to fit the space the screen gives it.
        GeometryReader { proxy in
            let scale = min(proxy.size.width / 342, proxy.size.height / 430)
            ZStack(alignment: .topLeading) {
                Canvas { context, _ in
                    context.scaleBy(x: scale, y: scale)
                    // Three faint arcs the concepts sit on.
                    for radius in Self.radii.dropFirst() {
                        var arc = Path()
                        arc.addArc(
                            center: Self.root, radius: radius,
                            startAngle: .degrees(-150), endAngle: .degrees(-30), clockwise: false
                        )
                        context.stroke(arc, with: .color(Theme.hairline), lineWidth: 1)
                    }
                    for concept in concepts {
                        guard let own = layout[concept.id] else {
                            print("😡 ERROR: Concept \(concept.id) is missing from the tree layout.")
                            continue
                        }
                        let isLocked = model.masteryLevel(of: concept.id) == .locked
                        for parentID in concept.parentIDs {
                            guard let parent = layout[parentID] else {
                                print("😡 ERROR: Parent concept \(parentID) is missing from the tree layout.")
                                continue
                            }
                            var line = Path()
                            line.move(to: point(parent))
                            line.addLine(to: point(own))
                            if isLocked {
                                context.stroke(
                                    line, with: .color(Theme.faint),
                                    style: StrokeStyle(lineWidth: 1.5, dash: [4, 4])
                                )
                            } else {
                                context.stroke(line, with: .color(Theme.green), lineWidth: 2)
                            }
                        }
                    }
                }
                ForEach(concepts) { concept in
                    if let position = layout[concept.id], let term = model.content.term(concept.id) {
                        let level = model.masteryLevel(of: concept.id)
                        let size: CGFloat = (position.ring == 0 ? 44 : 34) * scale
                        let centre = point(position)
                        Button {
                            onSelect(concept.id)
                        } label: {
                            VStack(spacing: 3 * scale) {
                                ZStack {
                                    if selected == concept.id {
                                        Diamond().stroke(Theme.green, lineWidth: 1.25)
                                            .frame(width: size + 14 * scale, height: size + 14 * scale)
                                    }
                                    Diamond().fill(Theme.eggshell).frame(width: size + 5, height: size + 5)
                                    ConceptDiamond(level: level).frame(width: size, height: size)
                                }
                                .frame(width: size + 16 * scale, height: size + 16 * scale)
                                Text(term.english.capitalizedFirst)
                                    .font(Theme.serif(12, weight: level == .locked ? .regular : .semibold))
                                    .dynamicTypeSize(...DynamicTypeSize.large)
                                    .foregroundStyle(level == .locked ? Theme.quiet : Theme.text)
                                    .padding(.horizontal, 3)
                                    .background(Theme.eggshell)
                                    .fixedSize()
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("concept-\(concept.id)")
                        .accessibilityLabel("\(term.english), \(level.name)")
                        .accessibilityAddTraits(selected == concept.id ? .isSelected : [])
                        .position(x: centre.x * scale, y: centre.y * scale + 9 * scale)
                    }
                }
            }
        }
    }

    private func point(_ position: Mastery.Position) -> CGPoint {
        let radius = Self.radii[min(position.ring, Self.radii.count - 1)]
        let angle = position.angle * .pi / 180
        return CGPoint(x: Self.root.x + radius * sin(angle), y: Self.root.y - radius * cos(angle))
    }
}

// MARK: One concept

struct ConceptView: View {
    @Environment(AppModel.self) private var model
    let concept: Concept

    var body: some View {
        let term = model.content.term(concept.id)
        let uses = model.content.uses(ofConcept: concept.id)
        let read = uses.filter { model.finished.contains($0.id) }.count
        VStack(spacing: 0) {
            HStack {
                BackLink(title: "Mastery") { model.masteryConceptID = nil }
                Spacer()
                Text(concept.branch).summaLabel().padding(.trailing, 12)
            }
            .padding(.horizontal, 12)
            .padding(.top, 6)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let term {
                        (Text(term.english.capitalizedFirst).font(Theme.display(44))
                            + Text(term.latin.map { "  (\($0))" } ?? "")
                            .font(Theme.serif(20)).italic().foregroundStyle(Theme.quiet))
                            .padding(.top, 8)
                            .accessibilityAddTraits(.isHeader)
                        Text(model.masterySummary(of: concept.id))
                            .font(Theme.serif(14))
                            .foregroundStyle(Theme.quiet)
                            .padding(.top, 6)
                            .accessibilityIdentifier("conceptSummary")
                    }
                    lineage.padding(.top, 22)
                    if let term {
                        Text(term.definition)
                            .font(Theme.serif(20))
                            .lineSpacing(5)
                            .padding(.top, 18)
                        if let pointer = term.sourceQuote, let quote = model.quoteText(at: pointer) {
                            PullQuote(
                                text: LessonText.quote("\u{201C}\(quote)\u{201D}"),
                                source: source(of: pointer),
                                size: 18
                            )
                            .padding(.top, 16)
                        }
                    }
                    SectionLabel(title: "Uses", trailing: "\(read) of \(uses.count) read").padding(.top, 28)
                    ForEach(uses) { article in
                        Button {
                            // Uses open in the Book. Reading there does not count.
                            model.bookPath = [.question(article.questionID), .article(article.id)]
                            model.tab = .book
                        } label: {
                            HStack(spacing: 12) {
                                Text(article.title)
                                    .font(Theme.serif(17))
                                    .multilineTextAlignment(.leading)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                Text(citation(article)).font(Theme.serif(13)).foregroundStyle(Theme.quiet)
                                StatusDiamond(status: model.finished.contains(article.id) ? .read : .notRead)
                            }
                            .padding(.vertical, 10)
                            .frame(minHeight: 58)
                            .overlay(alignment: .bottom) { Theme.hairline.frame(height: 1) }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("use-\(article.id)")
                    }
                }
                .padding(.horizontal, Theme.pagePadding)
                .padding(.bottom, 24)
            }
            SummaTabBar()
        }
        .foregroundStyle(Theme.text)
        .background(Theme.eggshell.ignoresSafeArea())
    }

    /// What this concept builds on, and what it leads to.
    @ViewBuilder
    private var lineage: some View {
        let parents = concept.parentIDs.compactMap { model.content.concept($0) }
        let children = model.content.children(ofConcept: concept.id)
        if !parents.isEmpty || !children.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                if !parents.isEmpty {
                    lineageRow("Builds on", parents)
                }
                if !children.isEmpty {
                    lineageRow("Leads to", children)
                }
            }
        }
    }

    private func lineageRow(_ title: String, _ concepts: [Concept]) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).summaLabel(tracking: 1.7)
            ForEach(concepts) { other in
                Button {
                    model.masteryConceptID = other.id
                } label: {
                    HStack(spacing: 10) {
                        ConceptDiamond(level: model.masteryLevel(of: other.id)).frame(width: 14, height: 14)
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

    private func source(of pointer: TextPointer) -> String? {
        guard let passage = model.content.bundle.passages.first(where: { $0.id == pointer.passageID }) else {
            print("😡 ERROR: No passage with id \(pointer.passageID).")
            return nil
        }
        guard let article = model.content.article(passage.articleID) else {
            print("😡 ERROR: Passage \(passage.id) points at missing article \(passage.articleID).")
            return nil
        }
        return "Summa \(citation(article)), \(passage.displayName)"
    }

    private func citation(_ article: Article) -> String {
        guard let question = model.question(of: article) else {
            print("😡 ERROR: Article \(article.id) has no question.")
            return ""
        }
        return "\(question.partID), \(question.number), \(article.number)"
    }
}

extension MasteryLevel {
    var name: String {
        switch self {
        case .locked: return "Locked"
        case .met: return "Met"
        case .learning: return "Learning"
        case .mastered: return "Mastered"
        }
    }
}

extension String {
    var capitalizedFirst: String {
        return prefix(1).uppercased() + dropFirst()
    }
}
