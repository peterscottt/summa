import SwiftUI

/// Close button and a centre slot. The top of every lesson screen.
struct LessonHeaderView<Center: View>: View {
    let onClose: () -> Void
    @ViewBuilder var center: Center

    var body: some View {
        HStack {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(Theme.text)
                    .frame(width: 14, height: 14)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("Close lesson")
            Spacer(minLength: 0)
            center
            Spacer(minLength: 0)
            Color.clear
                .frame(width: 52, height: 44)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 12)
        .padding(.top, 6)
    }
}
