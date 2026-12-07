# Summa App

@AGENTS.md

iPhone app that serves the Summa Theologiae as daily lessons with a Screen Time lock. A reader signs in once; after that it works with no connection. The v1 plan is `docs/summa-app-build-plan.md`. Where it disagrees with `docs/summa-app-concept.md`, the concept doc wins.

## Layout
- `project.yml`: XcodeGen. Run `xcodegen generate` after changing it, then commit the regenerated `Summa.xcodeproj` too. The project file is committed so the app opens in Xcode without XcodeGen.
- `Summa/`: SwiftUI app target, one View per file, each named for its view (see `AGENTS.md`).
  - `Summa/ContentView.swift`: the front door. It shows the sign-in screen or the app, and makes the `AppModel` for the signed-in reader.
  - `Summa/App/`: `AppModel`, the shared model every screen reads; `FirestoreUserStore`, the reader's saved data in Cloud Firestore; `AppModel+BookNavigation.swift`; small non-view types (`AppTab`, `ReadStatus`, `MapScreen`, `Reminder`, `AppStrings`).
  - `Summa/Screens/`: the screens. Folders `Session/`, `Book/`, `Map/` and `Mastery/` hold the views for those parts.
  - `Summa/Theme/`: colors and type (`Theme.swift`), shared views such as `ArrowLabelView` and `SectionLabelView`, and every small drawn outline in `Shapes.swift`.
- `Summa/Models/`: the logic, with no views and no Firebase (content models, session engine, clock, day boundary). `Store/` holds the saved records, `UserStoring` (the functions any store must have) and `LocalUserStore` (the stand-in store the tests use). Its tests are in `~/summa-tests/SummaTests/`.
- Tests are not in this repo. They live in `~/summa-tests` (beside this folder), whose `project.yml` includes this repo's `project.yml` and adds the `SummaTests` (unit, Swift Testing) and `SummaUITests` (XCTest) targets. Run them before merging any app change: `cd ~/summa-tests && xcodegen generate && xcodebuild test -project SummaWithTests.xcodeproj -scheme Summa -destination 'platform=iOS Simulator,id=<simulator id>' -derivedDataPath build`. Pick the simulator by id; picking by name has failed on this Mac. Add `-only-testing:SummaTests` for the unit tests alone. If an app change needs a test change, commit the test change in `~/summa-tests`.
- `firebase.json`, `firestore.rules`: the emulator's settings and the Security Rules. Peter publishes the rules in the Firebase console himself; the file is the copy the tests use.
- `Content/`: `lessons/*.json` are hand-written and reviewed; `content.json` is built from them by `scripts/build_content.py` and bundled into the app. Fonts live in `Summa/Resources/Fonts`.
- `docs/decisions-log.md`: every choice Claude made without asking. Add to it whenever you decide something unattended.
- `scripts/`: text pipeline scripts. Raw downloads go in `scripts/raw/` and are never edited by hand.

## Rules
- iOS 26 and up (raised from 18 on 2026-12-04 so the course's iOS 26 controls can be used). Firebase is the only server: email and password sign-in, and Cloud Firestore for everything a reader saves (`docs/firestore-prd.md`). No other server.
- `Summa/GoogleService-Info.plist` is not in Git. A fresh clone does not build until Peter's copy is put in `Summa/`. Never print, paste or commit it.
- Tests never touch the real Firebase project. UI tests pass `-localStore YES`; account and store tests use the emulator. Start it from the repo folder with `PATH=/opt/homebrew/opt/openjdk@21/bin:$HOME/.npm-global/bin:$PATH firebase emulators:start --only auth,firestore --project demo-summa`.
- Never loosen the Security Rules, and never publish them for Peter.
- One commit per ticket, ticket ID first: `SUM-07: ...`.
- A Summa day rolls over at 3 AM local, not midnight. A day is a plain `String` key such as `2026-11-24` (also the Firestore id of that day's session); the three functions in `Summa/Models/Time/DayKey.swift` make a key from a `Date`, add days to a key, and give a key's ISO week.
- Session clock counts everything inside the session (term cards and quizzes included) and pauses in the background. Smallest session is 5 minutes.
- A quote from the Summa is never stored as copied text. Store a pointer (passage, start, end).
- Screen Time lock code can only be tested on a real iPhone, not the simulator.
- The app takes testing launch arguments (debug builds): `-localStore YES` (no sign-in, no Firebase, saves to a file), `-firebaseEmulator YES` (Firebase calls go to the Local Emulator), `-resetStore YES` (deletes the local file; with the emulator, signs out), `-inMemoryStore YES`, `-skipSignup YES`, `-clockSpeed N`, `-summaNow yyyy-MM-ddTHH:mm:ss`.
- Colors, type and shared controls come from `Summa/Theme`. Follow `docs/summa-app-visual-direction.md`; the drawn screens are in `docs/screens/unpacked`.
- No AI features inside the app. AI only drafts content that people then check.
- Swift code in `Summa/` follows `AGENTS.md`. The approved exceptions are in `docs/agents-exceptions.md`.
