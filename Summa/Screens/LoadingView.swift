import SwiftUI

/// A spinner on the app's background, shown while something is being read.
struct LoadingView: View {
    var body: some View {
        return ProgressView()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.eggshell)
    }
}
