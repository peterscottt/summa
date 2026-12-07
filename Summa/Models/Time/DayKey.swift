import Foundation

// A Summa day is named by a String key such as "2026-11-24".
// The key is the Firestore document id of that day's session, so its format must never change.
// Keys in this format sort correctly as plain Strings, so `<` and `.min()` work on them.

/// How a key is written and read: year-month-day, always in plain Western digits.
/// `Date.ISO8601FormatStyle` is Apple's ready-made format for dates written like 2026-11-24.
/// Day arithmetic uses GMT, a time zone with no clock changes, so it never depends on the phone's time zone.
private let keyStyle = Date.ISO8601FormatStyle(timeZone: .gmt).year().month().day()

/// The key of the Summa day a moment belongs to.
/// A Summa day rolls over at 3 AM local time, not midnight, so a session
/// read at 1 AM still belongs to the evening it started in.
func dayKey(for date: Date, calendar: Calendar = .current) -> String {
    var anchor = date
    // Read the hour and step back a whole day. Subtracting three hours
    // would be wrong on the days the clocks change.
    if calendar.component(.hour, from: date) < 3 {
        anchor = calendar.date(byAdding: .day, value: -1, to: date) ?? date
    }
    return anchor.formatted(Date.ISO8601FormatStyle(timeZone: calendar.timeZone).year().month().day())
}

/// The key that is `days` days after `key` (or before it, when `days` is negative).
/// `Date(_:strategy:)` turns a String back into a Date, and throws if the String is not in that format.
func dayKey(_ key: String, addingDays days: Int) -> String {
    var calendar = Calendar(identifier: .iso8601)
    calendar.timeZone = .gmt
    do {
        let date = try Date(key, strategy: keyStyle)
        guard let moved = calendar.date(byAdding: .day, value: days, to: date) else {
            print("😡 ERROR: Could not add \(days) days to the day \(key)")
            return key
        }
        return moved.formatted(keyStyle)
    } catch {
        print("😡 ERROR: Could not read the day key \(key). \(error.localizedDescription)")
        return key
    }
}

/// The ISO week a day falls in (weeks start on Monday), for example "2026-W48".
/// Only the streak uses it, to allow one free missed day per week.
func weekKey(for key: String) -> String {
    do {
        let date = try Date(key, strategy: keyStyle)
        return date.formatted(Date.ISO8601FormatStyle(timeZone: .gmt).year().weekOfYear())
    } catch {
        print("😡 ERROR: Could not read the day key \(key). \(error.localizedDescription)")
        return ""
    }
}
