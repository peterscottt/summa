import SwiftUI

struct WelcomeView: View {
    let onStart: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            TilePatternView(tile: 44).frame(height: 44).clipped()
            Spacer(minLength: 20)
            RoseWindowView(count: 3, read: [], today: nil, showsNumerals: false)
                .frame(width: 220, height: 220)
                .accessibilityHidden(true)
            Text("The Summa\nTheologiae")
                .font(Theme.display(58))
                .multilineTextAlignment(.center)
                .lineSpacing(-4)
                .minimumScaleFactor(0.7)
                .padding(.top, 36)
                .padding(.horizontal, Theme.pagePadding)
                .accessibilityAddTraits(.isHeader)
            Text("Read Aquinas a little each day.")
                .font(Theme.serif(18))
                .padding(.top, 14)
            Spacer(minLength: 20)
            Button("Begin", action: onStart)
                .buttonStyle(.glassProminent)
                .buttonSizing(.flexible)
                .controlSize(.large)
                .font(Theme.display(22))
                .tint(Theme.eggshell)
                .foregroundStyle(Theme.green)
                .accessibilityIdentifier("welcomeBegin")
                .padding(.horizontal, Theme.pagePadding)
                .padding(.bottom, 18)
            TilePatternView(tile: 44).frame(height: 44).clipped()
        }
        .foregroundStyle(Theme.eggshell)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.green.ignoresSafeArea())
    }
}
