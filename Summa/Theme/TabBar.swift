import SwiftUI

enum AppTab: String, CaseIterable {
    case map, book, mastery

    var title: String {
        switch self {
        case .map: return "Map"
        case .book: return "Book"
        case .mastery: return "Mastery"
        }
    }
}

/// The three tabs, drawn flat as in the designs. The active tab is a filled block.
struct SummaTabBar: View {
    @Environment(AppModel.self) private var model
    /// True on the dark green screens.
    var dark = false

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases, id: \.self) { tab in
                let isActive = model.tab == tab
                Button {
                    model.tab = tab
                } label: {
                    VStack(spacing: 5) {
                        TabIcon(tab: tab)
                            .stroke(style: StrokeStyle(lineWidth: 1.6, lineJoin: .miter))
                            .frame(width: 22, height: 22)
                        Text(tab.title)
                            .font(Theme.serif(12, weight: .semibold))
                            .tracking(1.4)
                            .textCase(.uppercase)
                    }
                    .foregroundStyle(isActive ? activeInk : ink)
                    .frame(maxWidth: .infinity)
                    .frame(height: 60)
                    .background(isActive ? activeFill : Color.clear)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("tab-\(tab.rawValue)")
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(isActive ? [.isSelected] : [])
            }
        }
        .overlay(alignment: .top) {
            Rectangle().fill(dark ? Theme.eggshell : Theme.green).frame(height: 1.5)
        }
        .background(ground.ignoresSafeArea(edges: .bottom))
    }

    private var ink: Color {
        return dark ? Theme.eggshell : Theme.text
    }
    private var ground: Color {
        return dark ? Theme.green : Theme.eggshell
    }
    private var activeFill: Color {
        return dark ? Theme.eggshell : Theme.green
    }
    private var activeInk: Color {
        return dark ? Theme.green : Theme.eggshell
    }
}

/// How far along something is: used for the diamonds beside questions and articles.
enum ReadStatus {
    case read, inProgress, notRead

    var label: String {
        switch self {
        case .read: return "Read"
        case .inProgress: return "In progress"
        case .notRead: return "Not read"
        }
    }
}

/// Solid for read, a dot inside for in progress, an outline for not started.
struct StatusDiamond: View {
    let status: ReadStatus

    var body: some View {
        ZStack {
            switch status {
            case .read:
                Diamond().fill(Theme.green)
            case .inProgress:
                Diamond().stroke(Theme.green, lineWidth: 1.5).padding(1.2)
                Diamond().fill(Theme.green).padding(4.5)
            case .notRead:
                Diamond().stroke(Theme.faint, lineWidth: 1.5).padding(1.2)
            }
        }
        .frame(width: 14, height: 14)
        .accessibilityLabel(status.label)
    }
}

/// "‹ Contents" style back link used at the top of Book screens.
struct BackLink: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Chevron(pointsLeft: true).stroke(style: StrokeStyle(lineWidth: 1.8)).frame(width: 7, height: 12)
                Text(title).font(Theme.serif(15, weight: .semibold))
            }
            .foregroundStyle(Theme.green)
            .frame(height: 44)
            .padding(.horizontal, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("backLink")
    }
}

/// The bookmark ribbon. Filled when the place is bookmarked.
struct BookmarkButton: View {
    let isOn: Bool
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Ribbon()
                .fill(isOn ? Theme.green : Color.clear)
                .overlay(Ribbon().stroke(Theme.green, lineWidth: 1.6))
                .frame(width: 13, height: 18)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("bookmarkButton")
        .accessibilityLabel(label)
        .accessibilityValue(isOn ? "On" : "Off")
    }
}
