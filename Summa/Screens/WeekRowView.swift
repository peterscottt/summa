import SummaKit
import SwiftUI

/// Seven diamonds for the last week, ending with today.
struct WeekRowView: View {
    let days: [DayStatus]

    var body: some View {
        HStack(spacing: 14) {
            ForEach(0..<days.count, id: \.self) { index in
                let status = days[index]
                let isToday = index == days.count - 1
                ZStack {
                    switch status {
                    case .done:
                        Diamond().fill(Theme.eggshell).frame(width: isToday ? 16 : 14, height: isToday ? 16 : 14)
                    case .frozen:
                        // A frozen day: an outline with a small solid centre.
                        Diamond().stroke(Theme.eggshell, lineWidth: 1.5).frame(width: 12, height: 12)
                        Diamond().fill(Theme.eggshell).frame(width: 5, height: 5)
                    case .missed, .pending:
                        Diamond().stroke(Theme.eggshell, lineWidth: 1.5).frame(width: 12, height: 12)
                    }
                    if isToday {
                        Diamond().stroke(Theme.eggshell, lineWidth: 1.5).frame(width: 24, height: 24)
                    }
                }
                .frame(width: isToday ? 26 : 14, height: 26)
            }
        }
        .accessibilityElement()
        .accessibilityLabel(label)
    }

    private var label: String {
        let done = days.filter { $0 == .done }.count
        let frozen = days.filter { $0 == .frozen }.count
        var text = "\(done) of the last 7 days read"
        if frozen > 0 {
            text += ", \(frozen) covered by a freeze"
        }
        return text
    }
}
