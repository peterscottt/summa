import Foundation

/// Moving between questions and articles in the Book tab. The Book's
/// next and previous links use these.
extension AppModel {
    func neighbourQuestion(of question: Question?, forward: Bool) -> Question? {
        guard let question else { return nil }
        let all = content.questions(inPart: question.partID)
        return forward ? all.first { $0.number > question.number } : all.last { $0.number < question.number }
    }

    /// The question before or after this one, as a place the Book can go to.
    func neighbourTarget(of question: Question?, forward: Bool) -> BookTarget? {
        guard let neighbour = neighbourQuestion(of: question, forward: forward) else { return nil }
        return BookTarget(route: .question(neighbour.id), label: "Question \(neighbour.number)")
    }

    /// The article before or after this one in its question. After the last
    /// article, the next question's page; nothing before the first.
    func neighbourRoute(of article: Article?, forward: Bool) -> BookTarget? {
        guard let article else { return nil }
        guard let question = question(of: article) else {
            print("😡 ERROR: Article \(article.id) has no question.")
            return nil
        }
        let siblings = content.articles(inQuestion: question.id)
        guard let index = siblings.firstIndex(where: { $0.id == article.id }) else {
            print("😡 ERROR: Article \(article.id) is not in its question's article list.")
            return nil
        }
        let target = forward ? index + 1 : index - 1
        if siblings.indices.contains(target) {
            let other = siblings[target]
            return BookTarget(route: .article(other.id), label: "Article \(other.number)")
        }
        guard forward else { return nil }
        let all = content.questions(inPart: question.partID)
        guard let next = all.first(where: { $0.number > question.number }) else { return nil }
        return BookTarget(route: .question(next.id), label: "Question \(next.number)")
    }

    func goInBook(to target: BookTarget?) {
        guard let target else { return }
        switch target.route {
        case let .question(id):
            bookPath = [.question(id)]
        case let .article(id):
            guard let article = content.article(id) else {
                print("😡 ERROR: No article with id \(id).")
                return
            }
            guard let question = question(of: article) else {
                print("😡 ERROR: Article \(article.id) has no question.")
                return
            }
            bookPath = [.question(question.id), .article(id)]
        }
    }
}
