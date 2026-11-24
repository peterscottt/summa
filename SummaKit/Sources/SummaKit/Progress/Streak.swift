import Foundation

public enum DayStatus: String, Codable, Hashable, Sendable {
    /// The day's session was finished.
    case done
    /// A missed day covered by that week's freeze.
    case frozen
    case missed
    /// Today, not finished yet. It does not break the streak.
    case pending
}

public struct StreakResult: Hashable, Sendable {
    /// Number of finished days in the current streak. Frozen days keep it alive but do not add to it.
    public var count: Int
    public var frozenDays: [SummaDay]
    /// The last seven days, oldest first, ending with today.
    public var lastSeven: [DayStatus]
}

/// The streak is worked out from finished days. Nothing about it is stored.
///
/// A day counts when its session is done. One missed day in each ISO week
/// (Monday to Sunday) is covered by a freeze, as long as a finished day lies
/// on the far side of it.
public enum Streak {
    public static func evaluate(doneDays: Set<SummaDay>, today: SummaDay) -> StreakResult {
        var count = doneDays.contains(today) ? 1 : 0
        var frozen: [SummaDay] = []

        if let earliest = doneDays.min() {
            var pendingFrozen: [SummaDay] = []
            var usedWeeks: Set<String> = []
            var day = today.adding(days: -1)
            while day >= earliest {
                if doneDays.contains(day) {
                    count += 1
                    frozen += pendingFrozen
                    pendingFrozen = []
                } else if !usedWeeks.contains(day.weekKey) {
                    usedWeeks.insert(day.weekKey)
                    pendingFrozen.append(day)
                } else {
                    break
                }
                day = day.adding(days: -1)
            }
        }

        let frozenSet = Set(frozen)
        var lastSeven: [DayStatus] = []
        for offset in stride(from: 6, through: 0, by: -1) {
            let day = today.adding(days: -offset)
            if doneDays.contains(day) {
                lastSeven.append(.done)
            } else if frozenSet.contains(day) {
                lastSeven.append(.frozen)
            } else if day == today {
                lastSeven.append(.pending)
            } else {
                lastSeven.append(.missed)
            }
        }
        return StreakResult(count: count, frozenDays: frozen, lastSeven: lastSeven)
    }
}
