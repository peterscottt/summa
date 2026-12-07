# Summa

An iPhone app that makes reading the *Summa Theologiae* of Thomas Aquinas a daily habit. It serves the original text as short daily lessons, one article at a time. A reader signs in once. After that the app works with no connection.

Final project for BZAN2165 (Boston College), built in SwiftUI for iOS 26.

## What the app does

- **A daily session.** The reader sets how many minutes to read and types an intention, then begins. A clock counts the time spent inside the session and pauses when the app is in the background.
- **A lesson for each article.** Key-term cards come first, then the article itself (objections, answer, replies), then a three-question quiz. A wrong answer shows the right one and the exact line of the text it came from.
- **Review.** Quiz questions the reader missed come back for review.
- **Map tab.** A cathedral wall whose windows are the treatises. Each window fills in as its questions are read, and the wall leads to today's reading.
- **Book tab.** The text opened as a plain book: browse by question and article, search by word or by citation (such as `I-II.1.3`), keep bookmarks, and change the text size.
- **Mastery tab.** A tree of the concepts the reader has met, with how well each one is known.
- **Accounts.** Email and password sign-in. Streaks, progress, bookmarks and settings are saved for each reader and kept private to them.

The app ships with the first five questions of the Treatise on the Last End (I-II, questions 1 to 5): 40 articles, 80 key terms and 120 quiz questions. The text is the 1920 English Dominican Province translation, which is in the public domain.

Not built yet: the concept calls for locking chosen apps with Screen Time until the day's reading is done. That needs a paid Apple developer account and a real iPhone, and is not in this version.

## How it is built

- **SwiftUI only**, one View per file, following the course rules in `AGENTS.md`. Every technique in the app that was not taught in class is listed in `docs/agents-exceptions.md`.
- **Firebase** is the only server: Firebase Authentication for sign-in and Cloud Firestore for everything a reader saves. `firestore.rules` lets a reader read and write only their own data.
- **The lessons are bundled with the app** as `Content/content.json`, so reading needs no connection. A quote from the Summa is stored as a pointer into the text (passage, start, end), never as copied text.
- **The logic has no views and no Firebase.** The session engine, the clock and the day boundary live in `Summa/Models` and are tested on their own. A Summa day rolls over at 3 AM, not midnight.
- **No AI features inside the app.**

## Open the project on a fresh clone

Put your own copy of `GoogleService-Info.plist` in the `Summa/` folder, next to `ContentView.swift`. The file comes from the Firebase console. It is not in Git and must never be committed.

Then open `Summa.xcodeproj` in Xcode. The app needs iOS 26 or later.

The project file is built from `project.yml` by XcodeGen. After a file is added, moved or deleted, install XcodeGen (`brew install xcodegen`), run `xcodegen generate` from the repo folder, and commit the new `Summa.xcodeproj`.

## Run the tests

The tests are not in this repo, so that it holds only the app. They live in their own repo, [summa-tests](https://github.com/peterscottt/summa-tests), cloned into a folder beside this one (`~/summa-tests`). It builds the app from this folder and runs the logic tests, the emulator tests and the UI tests against it. That repo's `README.md` has the commands.

Run them before merging a change to the app. The sign-in and Firestore tests need the Firebase Local Emulator, started from this folder:

    PATH=/opt/homebrew/opt/openjdk@21/bin:$HOME/.npm-global/bin:$PATH firebase emulators:start --only auth,firestore --project demo-summa

Tests never touch the real Firebase project.

## Where things are

- `Summa/`: the SwiftUI app.
  - `Summa/ContentView.swift`: the front door. It shows the sign-in screen or the app.
  - `Summa/App/`: `AppModel`, the shared model every screen reads, and `FirestoreUserStore`, the reader's saved data.
  - `Summa/Screens/`: the screens, with folders for the session, the Book, the Map and Mastery.
  - `Summa/Theme/`: colors, type and shared views.
  - `Summa/Models/`: the logic (lessons, the session clock, the day boundary).
- `Content/`: the lesson text. `lessons/*.json` are hand-written and reviewed; `content.json` is built from them by `scripts/build_content.py`.
- `docs/`: the concept, the build plan, the decisions log, and `agents-exceptions.md`.
- `AGENTS.md`: the course's code rules that the app target follows.
- `firebase.json`, `firestore.rules`: the emulator's settings and the Security Rules.
