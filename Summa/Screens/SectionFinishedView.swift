import SwiftUI

/// Shown on Today once every article in the treatise is read.
struct SectionFinishedView: View {
    var body: some View {
        VStack(spacing: 12) {
            Spacer()
            Text("Treatise on Happiness")
                .summaLabel(color: Theme.eggshell)
            Text("Read")
                .font(Theme.display(56))
            Text("More is coming.")
                .font(Theme.serif(18))
            Spacer()
        }
    }
}
