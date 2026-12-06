# Summa

An iPhone app that serves the Summa Theologiae of Thomas Aquinas as short daily lessons.
A reader signs in once. After that the app works with no connection.

## Open the project on a fresh clone

Put your own copy of `GoogleService-Info.plist` in the `Summa/` folder, next to `ContentView.swift`. The file comes from the Firebase console. It is not in Git and must never be committed.

Then open `Summa.xcodeproj` in Xcode. The app needs iOS 26 or later.

The project file is built from `project.yml` by XcodeGen. After a file is added, moved or deleted, install XcodeGen (`brew install xcodegen`), run `xcodegen generate` from the repo folder, and commit the new `Summa.xcodeproj`.

## Run the tests

The tests are not in this repo, so that it holds only the app. They live in a folder beside this one, `~/summa-tests`, which builds the app from this folder and runs the logic tests, the emulator tests and the UI tests against it. That folder's `README.md` has the commands.

Run them before merging a change to the app. The sign-in and Firestore tests need the Firebase Local Emulator, started from this folder:

    PATH=/opt/homebrew/opt/openjdk@21/bin:$HOME/.npm-global/bin:$PATH firebase emulators:start --only auth,firestore --project demo-summa

Tests never touch the real Firebase project.

## Where things are

- `Summa/`: the SwiftUI app. One View per file.
- `Summa/Models/`: the logic (lessons, the session clock, the day boundary). It has no views and no Firebase.
- `Content/`: the lesson text the app ships with.
- `docs/`: plans, the decisions log, and `agents-exceptions.md`, which lists every technique in the app that was not taught in class.
- `AGENTS.md`: the course's code rules that the app target follows.
