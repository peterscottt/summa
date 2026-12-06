# Summa

An iPhone app that serves the Summa Theologiae of Thomas Aquinas as short daily lessons.
A reader signs in once. After that the app works with no connection.

## Open the project on a fresh clone

The Xcode project file is not in Git. It is built from `project.yml`. Do these three steps before opening anything:

1. Install XcodeGen:

       brew install xcodegen

2. From the repo folder, build the project file:

       xcodegen generate

   Run this again whenever a file is added, moved or deleted.

3. Put your own copy of `GoogleService-Info.plist` in the `Summa/` folder, next to `ContentView.swift`. The file comes from the Firebase console. It is not in Git and must never be committed.

Then open `Summa.xcodeproj` in Xcode. The app needs iOS 18 or later.

## Run the tests

There are three sets of tests.

**Logic tests (SummaKit).** These take seconds and need no Simulator:

    cd SummaKit && swift test

**UI tests and emulator tests.** These run in the Simulator. Find a simulator id with `xcrun simctl list devices available`, then:

    xcodebuild test -project Summa.xcodeproj -scheme Summa -destination 'platform=iOS Simulator,id=<simulator id>' -derivedDataPath build

Pick the simulator by id, not by name. Run only one `xcodebuild` at a time, and keep the Mac plugged in so it does not sleep during a run.

**The Firebase Local Emulator.** The sign-in tests and the Firestore tests skip themselves unless the emulator is running. Start it from the repo folder first:

    PATH=/opt/homebrew/opt/openjdk@21/bin:$HOME/.npm-global/bin:$PATH firebase emulators:start --only auth,firestore --project demo-summa

Tests never touch the real Firebase project.

## Where things are

- `Summa/`: the SwiftUI app. One View per file.
- `SummaKit/`: a Swift package with the logic (lessons, the session clock, the day boundary). It has no Firebase.
- `SummaUITests/` and `SummaTests/`: the UI tests and the emulator tests.
- `Content/`: the lesson text the app ships with.
- `docs/`: plans, the decisions log, and `agents-exceptions.md`, which lists every technique in the app that was not taught in class.
- `AGENTS.md`: the course's code rules that the app target follows.
