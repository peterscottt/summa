import SwiftUI

/// One Settings row: a title, its value, and a chevron when it opens something.
struct SettingsRowView: View {
    let title: String
    let value: String
    let chevron: Bool

    var body: some View {
        HStack(spacing: 12) {
            Text(title).font(Theme.serif(17))
            Spacer()
            Text(value).font(Theme.serif(15)).foregroundStyle(Theme.quiet)
            if chevron {
                Image(systemName: "chevron.right").resizable().scaledToFit().accessibilityHidden(true).foregroundStyle(Theme.green).frame(width: 6, height: 11)
            }
        }
        .frame(minHeight: 50)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VStack(spacing: 0) {
        SettingsRowView(title: "Text size", value: "Medium", chevron: true)
        SettingsRowView(title: "Version", value: "1.0", chevron: false)
    }
    .padding()
}
