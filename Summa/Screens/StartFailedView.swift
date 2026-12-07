import SwiftUI

/// Shown when the app cannot start or cannot read the reader's data.
/// A "Try Again" button appears only when there is something to retry.
struct StartFailedView: View {
    let title: String
    let message: String
    /// Nil means there is nothing to retry, so no button is shown.
    let retry: (() -> Void)?

    var body: some View {
        return VStack(spacing: 12) {
            Text(title)
                .font(Theme.display(28))
            Text(message)
                .font(Theme.serif(15))
                .multilineTextAlignment(.center)
            if let retry {
                Button("Try Again") {
                    retry()
                }
                .buttonStyle(.glassProminent)
                .buttonSizing(.flexible)
                .controlSize(.large)
                .font(Theme.display(22))
                .tint(Theme.green)
                .foregroundStyle(Theme.eggshell)
                .accessibilityIdentifier("startRetry")
            }
        }
        .foregroundStyle(Theme.text)
        .padding(Theme.pagePadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.eggshell)
    }
}
