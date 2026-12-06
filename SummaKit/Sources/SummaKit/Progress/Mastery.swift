import Foundation

public enum MasteryLevel: Int, Comparable, Hashable, Sendable {
    /// Not met yet.
    case locked
    /// Its card has been seen: one article that uses it is finished.
    case met
    case learning
    case mastered

    public static func < (lhs: MasteryLevel, rhs: MasteryLevel) -> Bool {
        return lhs.rawValue < rhs.rawValue
    }
}

/// Mastery can only be earned by reading the articles where a concept appears.
///
/// The thresholds are provisional (build plan open question 8).
public enum Mastery {
    public static let usesToLearn = 2
    public static let usesToMaster = 5

    /// The level of a concept from how many finished lesson articles use it.
    public static func level(finishedUses: Int) -> MasteryLevel {
        if finishedUses >= usesToMaster { return .mastered }
        if finishedUses >= usesToLearn { return .learning }
        if finishedUses >= 1 { return .met }
        return .locked
    }

    /// How many more finished uses the next level needs. Nil once mastered.
    public static func usesToNextLevel(finishedUses: Int) -> Int? {
        if finishedUses >= usesToMaster { return nil }
        if finishedUses >= usesToLearn { return usesToMaster - finishedUses }
        if finishedUses >= 1 { return usesToLearn - finishedUses }
        return 1
    }

    /// Where a concept sits on the fan-shaped tree.
    public struct Position: Hashable, Sendable {
        /// 0 is the root at the bottom. Each step out is one ring.
        public var ring: Int
        /// Degrees from straight up. Negative is to the left.
        public var angle: Double
    }

    /// Lays one branch out as a fan: a concept's ring is how far it is from a
    /// root, and each ring spreads its concepts evenly, keeping children near
    /// their parents.
    public static func layout(_ concepts: [Concept], spread: Double = 110) -> [String: Position] {
        let byID = Dictionary(concepts.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        var rings: [String: Int] = [:]

        func ring(of id: String, visiting: Set<String>) -> Int {
            if let known = rings[id] { return known }
            guard let concept = byID[id], !visiting.contains(id) else { return 0 }
            let parents = concept.parentIDs.filter { byID[$0] != nil }
            let value = parents.isEmpty
                ? 0
                : 1 + (parents.map { ring(of: $0, visiting: visiting.union([id])) }.max() ?? 0)
            rings[id] = value
            return value
        }
        for concept in concepts {
            _ = ring(of: concept.id, visiting: [])
        }

        var positions: [String: Position] = [:]
        let highest = rings.values.max() ?? 0
        for level in 0...highest {
            let members = concepts.enumerated().filter { rings[$0.element.id] == level }
            let ordered = members.sorted { left, right in
                func anchor(_ concept: Concept) -> Double {
                    let angles = concept.parentIDs.compactMap { positions[$0]?.angle }
                    return angles.isEmpty ? 0 : angles.reduce(0, +) / Double(angles.count)
                }
                let leftAnchor = anchor(left.element)
                let rightAnchor = anchor(right.element)
                return leftAnchor == rightAnchor ? left.offset < right.offset : leftAnchor < rightAnchor
            }
            for (index, member) in ordered.enumerated() {
                let angle = ordered.count == 1
                    ? 0
                    : -spread / 2 + spread * (Double(index) + 0.5) / Double(ordered.count)
                positions[member.element.id] = Position(ring: level, angle: angle)
            }
        }
        return positions
    }
}
