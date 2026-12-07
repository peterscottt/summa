import SwiftUI

/// A small green uppercase label with a thin green line running to the right.
struct SectionLabelView: View {
    let title: String
    var trailing: String?

    var body: some View {
        HStack(spacing: 12) {
            Text(title).summaLabel()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Rectangle().fill(Theme.green).frame(height: 1)
            if let trailing {
                Text(trailing)
                    .font(Theme.serif(13))
                    .foregroundStyle(Theme.quiet)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VStack(spacing: 20) {
        SectionLabelView(title: "Today")
        SectionLabelView(title: "Bookmarks", trailing: "3 saved")
    }
    .padding()
}
