import SwiftUI

struct BookContentsView: View {
    @Environment(AppModel.self) private var model
    @State private var query = ""
    @State private var openParts: Set<String> = []

    var body: some View {
        VStack(spacing: 0) {
            TilePatternView(color: Theme.green, tile: 22).frame(height: 22).clipped()
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Summa Theologiae")
                        .font(Theme.display(34))
                        .frame(maxWidth: .infinity)
                        .padding(.top, 16)
                        .accessibilityAddTraits(.isHeader)
                    BookSearchFieldView(query: $query).padding(.top, 14)
                    if isSearching {
                        BookSearchResultsView(query: query)
                    } else {
                        BookmarksView()
                        BookPartsView(openParts: $openParts)
                    }
                }
                .padding(.horizontal, Theme.pagePadding)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.immediately)
            SummaTabBarView()
        }
        .foregroundStyle(Theme.text)
        .background(Theme.eggshell.ignoresSafeArea())
        .onAppear {
            if openParts.isEmpty, let first = model.content.bundle.parts.sorted(by: { $0.order < $1.order }).first {
                openParts = [first.id]
            }
        }
    }

    private var isSearching: Bool {
        return query.trimmingCharacters(in: .whitespaces).count >= 2
    }
}
