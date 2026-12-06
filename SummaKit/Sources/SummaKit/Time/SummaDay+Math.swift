import Foundation

extension SummaDay {
    /// Day arithmetic happens in a fixed calendar so it never depends on the phone's time zone.
    private static let mathCalendar: Calendar = {
        var calendar = Calendar(identifier: .iso8601)
        calendar.timeZone = .gmt
        return calendar
    }()

    /// Parses a stored key such as "2026-11-24".
    public init?(key: String) {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        self.init(year: parts[0], month: parts[1], day: parts[2])
    }

    private var noon: Date {
        var parts = DateComponents()
        parts.year = year
        parts.month = month
        parts.day = day
        parts.hour = 12
        return Self.mathCalendar.date(from: parts) ?? .distantPast
    }

    public func adding(days: Int) -> SummaDay {
        let moved = Self.mathCalendar.date(byAdding: .day, value: days, to: noon) ?? noon
        let parts = Self.mathCalendar.dateComponents([.year, .month, .day], from: moved)
        return SummaDay(year: parts.year ?? year, month: parts.month ?? month, day: parts.day ?? day)
    }

    /// The ISO week this day falls in (weeks start on Monday), for example "2026-W48".
    public var weekKey: String {
        let parts = Self.mathCalendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: noon)
        return "\(Self.padded(parts.yearForWeekOfYear ?? 0, digits: 4))-W\(Self.padded(parts.weekOfYear ?? 0, digits: 2))"
    }
}
