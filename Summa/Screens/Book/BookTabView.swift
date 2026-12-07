import SwiftUI

/// The Book tab: the text as a plain book. Reading here does not count toward
/// the streak, the map, mastery or the app unlock.
struct BookTabView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        NavigationStack(path: $model.bookPath) {
            BookContentsView()
                .navigationDestination(for: BookRoute.self) { route in
                    switch route {
                    case let .question(id): BookQuestionView(questionID: id)
                    case let .article(id): BookArticleView(articleID: id)
                    }
                }
        }
        .tint(Theme.text)
    }
}
