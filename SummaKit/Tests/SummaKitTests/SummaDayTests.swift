import Foundation
import Testing
@testable import SummaKit

private func calendar(_ zone: String) -> Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: zone)!
    return calendar
}

private let newYork = calendar("America/New_York")
private let london = calendar("Europe/London")

private func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int,
                  in calendar: Calendar) -> Date {
    var parts = DateComponents()
    parts.year = year
    parts.month = month
    parts.day = day
    parts.hour = hour
    parts.minute = minute
    return calendar.date(from: parts)!
}

@Test func dayRollsOverAtThreeNotMidnight() {
    #expect(SummaDay(containing: date(2026, 11, 25, 2, 59, in: newYork), calendar: newYork).key == "2026-11-24")
    #expect(SummaDay(containing: date(2026, 11, 25, 3, 0, in: newYork), calendar: newYork).key == "2026-11-25")
    #expect(SummaDay(containing: date(2026, 11, 25, 23, 59, in: newYork), calendar: newYork).key == "2026-11-25")
    #expect(SummaDay(containing: date(2026, 11, 26, 0, 0, in: newYork), calendar: newYork).key == "2026-11-25")
}

@Test func earlyHoursOfNewYearBelongToOldYear() {
    #expect(SummaDay(containing: date(2027, 1, 1, 1, 0, in: newYork), calendar: newYork).key == "2026-12-31")
}

@Test func springForwardDayStillSplitsAtThree() {
    // On 2027-03-14 in New York, clocks jump from 2:00 to 3:00.
    #expect(SummaDay(containing: date(2027, 3, 14, 1, 30, in: newYork), calendar: newYork).key == "2027-03-13")
    #expect(SummaDay(containing: date(2027, 3, 14, 3, 30, in: newYork), calendar: newYork).key == "2027-03-14")
}

@Test func sameMomentCanBeDifferentDaysInDifferentZones() {
    // 2 AM in New York is 7 AM in London.
    let moment = date(2026, 11, 25, 2, 0, in: newYork)
    #expect(SummaDay(containing: moment, calendar: newYork).key == "2026-11-24")
    #expect(SummaDay(containing: moment, calendar: london).key == "2026-11-25")
}

@Test func dayEndsAtThreeTheNextMorning() {
    let day = SummaDay(year: 2026, month: 11, day: 24)
    #expect(day.end(calendar: newYork) == date(2026, 11, 25, 3, 0, in: newYork))
    let lastOfMonth = SummaDay(year: 2026, month: 11, day: 30)
    #expect(lastOfMonth.end(calendar: newYork) == date(2026, 12, 1, 3, 0, in: newYork))
}

@Test func daysCompareInCalendarOrder() {
    #expect(SummaDay(year: 2026, month: 11, day: 30) < SummaDay(year: 2026, month: 12, day: 1))
    #expect(SummaDay(year: 2026, month: 12, day: 31) < SummaDay(year: 2027, month: 1, day: 1))
    #expect(SummaDay(year: 2026, month: 3, day: 4).key == "2026-03-04")
}
