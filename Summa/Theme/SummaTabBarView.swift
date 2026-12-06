import SwiftUI

/// The three tabs, drawn flat as in the designs. The active tab is a filled block.
struct SummaTabBarView: View {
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
