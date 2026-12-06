import Foundation

/// A Summa day. It rolls over at 3 AM local time, not midnight, so a session
/// read at 1 AM still belongs to the evening it started in.
///
/// A day is worked out once, in the reader's time zone at that moment, and then
/// stored as its `key`. Changing time zone later never rewrites a stored day.
public struct SummaDay: Hashable, Codable, Sendable, Comparable, CustomStringConvertible {
    public static let rolloverHour = 3

    public let year: Int
    public let month: Int
    public let day: Int

    public init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    public init(containing date: Date, calendar: Calendar = .current) {
        let hour = calendar.component(.hour, from: date)
        let anchor = hour < Self.rolloverHour
            ? (calendar.date(byAdding: .day, value: -1, to: date) ?? date)
            : date
        let parts = calendar.dateComponents([.year, .month, .day], from: anchor)
        self.init(year: parts.year ?? 0, month: parts.month ?? 0, day: parts.day ?? 0)
    }

    /// Stable storage key, for example "2026-11-24".
    public var key: String {
        return "\(Self.padded(year, digits: 4))-\(Self.padded(month, digits: 2))-\(Self.padded(day, digits: 2))"
    }

    /// A whole number with leading zeros, always in plain Western digits,
    /// because these strings are saved as keys. "%04d" would do the same,
    /// but the course rules ask for .formatted.
    static func padded(_ value: Int, digits: Int) -> String {
        return value.formatted(
            .number.precision(.integerLength(digits...)).grouping(.never).locale(Locale(identifier: "en_US_POSIX"))
        )
    }

    public var description: String { return key }

    public static func < (lhs: SummaDay, rhs: SummaDay) -> Bool {
        return (lhs.year, lhs.month, lhs.day) < (rhs.year, rhs.month, rhs.day)
    }

    /// The moment this day ends and the next begins: 3 AM on the following calendar day.
    public func end(calendar: Calendar = .current) -> Date? {
        var parts = DateComponents()
        parts.year = year
        parts.month = month
        parts.day = day + 1
        parts.hour = Self.rolloverHour
        return calendar.date(from: parts)
    }
}
