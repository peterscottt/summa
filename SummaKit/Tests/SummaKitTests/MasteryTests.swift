import Foundation
import Testing
@testable import SummaKit

@Test func levelsFollowFinishedUses() {
    #expect(Mastery.level(finishedUses: 0) == .locked)
    #expect(Mastery.level(finishedUses: 1) == .met)
    #expect(Mastery.level(finishedUses: 2) == .learning)
    #expect(Mastery.level(finishedUses: 4) == .learning)
    #expect(Mastery.level(finishedUses: 5) == .mastered)
    #expect(Mastery.level(finishedUses: 40) == .mastered)
    #expect(MasteryLevel.locked < .met)
    #expect(MasteryLevel.learning < .mastered)
}

@Test func usesNeededForTheNextLevel() {
    #expect(Mastery.usesToNextLevel(finishedUses: 0) == 1)
    #expect(Mastery.usesToNextLevel(finishedUses: 1) == 1)
    #expect(Mastery.usesToNextLevel(finishedUses: 2) == 3)
    #expect(Mastery.usesToNextLevel(finishedUses: 4) == 1)
    #expect(Mastery.usesToNextLevel(finishedUses: 5) == nil)
}

private func concept(_ id: String, _ parents: [String] = []) -> Concept {
    Concept(id: id, branch: "Action", parentIDs: parents)
}

@Test func theRootSitsAtTheBottomInTheMiddle() {
    let layout = Mastery.layout([concept("root")])
    #expect(layout["root"] == Mastery.Position(ring: 0, angle: 0))
}

@Test func childrenFanOutEvenlyOnTheNextRing() throws {
    let layout = Mastery.layout(
        [concept("root"), concept("a", ["root"]), concept("b", ["root"]), concept("c", ["root"])],
        spread: 120
    )
    #expect(layout["a"] == Mastery.Position(ring: 1, angle: -40))
    #expect(layout["b"] == Mastery.Position(ring: 1, angle: 0))
    #expect(layout["c"] == Mastery.Position(ring: 1, angle: 40))
}

@Test func grandchildrenStayNearTheirParents() throws {
    // "late" is listed first but hangs off the right-hand parent, so it goes right.
    let layout = Mastery.layout(
        [
            concept("root"), concept("left", ["root"]), concept("right", ["root"]),
            concept("late", ["right"]), concept("early", ["left"]),
        ],
        spread: 120
    )
    let early = try #require(layout["early"])
    let late = try #require(layout["late"])
    #expect(early.ring == 2)
    #expect(late.ring == 2)
    #expect(early.angle < late.angle)
}

@Test func aConceptWithTwoParentsGoesOneRingBeyondTheFarther() throws {
    let layout = Mastery.layout([
        concept("root"), concept("mid", ["root"]), concept("far", ["mid"]), concept("both", ["root", "far"]),
    ])
    #expect(layout["both"]?.ring == 3)
}

@Test func layoutSurvivesBadInput() {
    // Unknown parents are ignored and a cycle does not hang.
    let layout = Mastery.layout([concept("a", ["ghost"]), concept("b", ["c"]), concept("c", ["b"])])
    #expect(layout["a"]?.ring == 0)
    #expect(layout.count == 3)
    #expect(Mastery.layout([]).isEmpty)
}
