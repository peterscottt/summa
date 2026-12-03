import SwiftUI

/// A green outlined square holding the first letter of the reader's name.
struct ProfileInitialView: View {
    let name: String

    var body: some View {
        // An empty name shows a question mark.
        let letter = name.first.map { String($0).uppercased() } ?? "?"
        return Text(letter)
            .font(Theme.display(40))
            .foregroundStyle(Theme.green)
            .frame(width: 72, height: 72)
            .background(Theme.eggshell)
            .overlay(Rectangle().stroke(Theme.green, lineWidth: 2))
            .accessibilityHidden(true)
    }
}
