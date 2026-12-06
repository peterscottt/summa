# Summa

An iPhone app that serves the Summa Theologiae of Thomas Aquinas as short daily lessons.
A reader signs in once. After that the app works with no connection.

## Open the project on a fresh clone

Put your own copy of `GoogleService-Info.plist` in the `Summa/` folder, next to `ContentView.swift`. The file comes from the Firebase console. It is not in Git and must never be committed.

Then open `Summa.xcodeproj` in Xcode. The app needs iOS 26 or later.

The project file is built from `project.yml` by XcodeGen. After a file is added, moved or deleted, install XcodeGen (`brew install xcodegen`), run `xcodegen generate` from the repo folder, and commit the new `Summa.xcodeproj`.

## Run the tests

There are three sets of tests: logic tests, emulator tests and UI tests. All of them run in the Simulator. Find a simulator id with `xcrun simctl list devices available`, then:

    xcodebuild test -project Summa.xcodeproj -scheme Summa -destination 'platform=iOS Simulator,id=<simulator id>' -derivedDataPath build

To run only the logic and emulator tests, which takes about a minute, add `-only-testing:SummaTests` to that command.

Pick the simulator by id, not by name. Run only one `xcodebuild` at a time, and keep the Mac plugged in so it does not sleep during a run.

**The Firebase Local Emulator.** The sign-in tests and the Firestore tests skip themselves unless the emulator is running. Start it from the repo folder first:

    PATH=/opt/homebrew/opt/openjdk@21/bin:$HOME/.npm-global/bin:$PATH firebase emulators:start --only auth,firestore --project demo-summa

Tests never touch the real Firebase project.

## Where things are

- `Summa/`: the SwiftUI app. One View per file.
- `Summa/Models/`: the logic (lessons, the session clock, the day boundary). It has no views and no Firebase.
- `SummaUITests/`: the UI tests.
- `SummaTests/`: the logic tests and the emulator tests.
- `Content/`: the lesson text the app ships with.
- `docs/`: plans, the decisions log, and `agents-exceptions.md`, which lists every technique in the app that was not taught in class.
- `AGENTS.md`: the course's code rules that the app target follows.
