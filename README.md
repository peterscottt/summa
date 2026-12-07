# Summa

Summa is an iPhone app that makes reading the *Summa Theologiae* of Thomas Aquinas a daily habit. It serves the original text as short daily lessons, one article at a time: key-term cards first, then the article, then a short quiz. A reader signs in once, and their progress, bookmarks and settings are saved to their account.

Final project for BZAN2165 (Boston College), built in SwiftUI for iOS 26.

## Key technologies

- **SwiftUI** for every screen, with `NavigationStack`, `TabView`, `List` with swipe to delete, sheets and toolbars
- **Firebase Authentication** for email and password sign-in
- **Cloud Firestore** for everything a reader saves (progress, streaks, bookmarks, settings), with Security Rules that keep each reader's data private to them
- **SwiftUI `Canvas`** for the drawings made in code: the cathedral wall on the Map, the rose window and the mastery tree
- **`@Observable`** for the one shared model that every screen reads
- **Bundled JSON content** decoded with `Codable`, so the lessons work with no connection
- **Swift Testing and XCTest** for the logic tests and UI tests, kept in a separate repo: [summa-tests](https://github.com/peterscottt/summa-tests)

## Demo video

A 60 second walkthrough of the app. Click the picture to watch it.

<a href="https://drive.google.com/file/d/1x7z7S1GULl2Etp0b0gZU4QDhReuszyQn/view?usp=sharing">
  <img src="docs/readme/map.png" width="180" alt="Watch the Summa demo video">
</a>

[Watch the demo video](https://drive.google.com/file/d/1x7z7S1GULl2Etp0b0gZU4QDhReuszyQn/view?usp=sharing)

## Screenshots

<p>
  <img src="docs/readme/welcome.png" width="180" alt="Welcome screen">
  <img src="docs/readme/today.png" width="180" alt="Today's reading">
  <img src="docs/readme/term-card.png" width="180" alt="A key term card">
  <img src="docs/readme/reading.png" width="180" alt="Reading an article">
</p>
<p>
  <img src="docs/readme/map.png" width="180" alt="The Map: a cathedral wall with one window for each treatise">
  <img src="docs/readme/book.png" width="180" alt="The Book tab">
  <img src="docs/readme/mastery.png" width="180" alt="The Mastery tree">
</p>

## What the app does

- **A daily session.** The reader sets how many minutes to read and types an intention. A clock counts the time spent inside the session and pauses when the app is in the background.
- **A lesson for each article.** Key-term cards, then the article itself (objections, answer, replies), then a three-question quiz. A wrong answer shows the right one and the line of the text it came from.
- **Map tab.** A cathedral wall whose windows are the treatises. It leads to today's reading.
- **Book tab.** The text opened as a plain book: browse by question and article, search, and keep bookmarks.
- **Mastery tab.** A tree of the concepts the reader has met, with how well each one is known.

The app ships with the first five questions of the Treatise on the Last End (I-II, questions 1 to 5): 40 articles, 80 key terms and 120 quiz questions. The text is the 1920 English Dominican Province translation, which is in the public domain.

## Open the project

Put your own copy of `GoogleService-Info.plist` (from the Firebase console) in the `Summa/` folder, then open `Summa.xcodeproj` in Xcode. The file is not in Git and must never be committed. The app needs iOS 26 or later.

The code follows the course rules in `AGENTS.md`. Techniques that were not taught in class are listed in `docs/agents-exceptions.md`, and `AI_Reflection.md` describes how AI was used.

## Contact

Peter Scott: [LinkedIn](https://www.linkedin.com/in/peterjyscott)
