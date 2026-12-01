import SwiftUI

/// The search box at the top of the contents page.
struct BookSearchFieldView: View {
    @Binding var query: String
    @FocusState private var searching: Bool

    var body: some View {
        HStack(spacing: 10) {
            SearchGlass().stroke(Theme.green, lineWidth: 1.8).frame(width: 17, height: 17)
            TextField(
                "", text: $query,
                prompt: Text("Search a word or a citation").foregroundStyle(Theme.quiet)
            )
            .font(Theme.serif(17))
            .focused($searching)
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .submitLabel(.search)
            .accessibilityIdentifier("bookSearch")
            .accessibilityLabel("Search the Summa")
            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    CrossShape().stroke(Theme.quiet, lineWidth: 1.6).frame(width: 11, height: 11)
                        .frame(width: 32, height: 44)
                }
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.leading, 14)
        .padding(.trailing, 4)
        .frame(height: 48)
        .background(Theme.lightEggshell)
        .overlay(Rectangle().strokeBorder(Theme.green, lineWidth: 1.5))
    }
}
