import SummaKit
import SwiftUI

/// The fan drawing, in the design's 342 by 430 box.
struct SkillTreeView: View {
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
                                    ConceptDiamondView(level: level).frame(width: size, height: size)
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
