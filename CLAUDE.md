# Summa App

Offline-first iPhone app that serves the Summa Theologiae as daily lessons with a Screen Time lock. The v1 plan is `docs/summa-app-build-plan.md`. Where it disagrees with `docs/summa-app-concept.md`, the concept doc wins.

## Layout
- `project.yml`: XcodeGen. Run `xcodegen generate` after changing it. `Summa.xcodeproj` is not committed.
- `Summa/`: SwiftUI app target, one View per file, each named for its view (see `AGENTS.md`).
  - `Summa/App/`: `AppModel`, the shared model every screen reads; `AppModel+BookNavigation.swift`; small non-view types (`AppTab`, `ReadStatus`, `MapScreen`, `Reminder`, `AppStrings`).
  - `Summa/Screens/`: the screens. Folders `Session/`, `Book/`, `Map/` and `Mastery/` hold the views for those parts.
  - `Summa/Theme/`: colors and type (`Theme.swift`), shared views such as `MainButtonStyle` and `SummaTabBarView`, and every small drawn outline in `Shapes.swift`.
- `SummaKit/`: Swift package for logic (content models, session engine, clock, day boundary). Test with `cd SummaKit && swift test`.
- `SummaUITests/`: end-to-end tests that drive the real UI. Run with `xcodebuild test -project Summa.xcodeproj -scheme Summa -destination 'platform=iOS Simulator,id=<simulator id>' -derivedDataPath build`. Pick the simulator by id; picking by name has failed on this Mac.
- `Content/`: `lessons/*.json` are hand-written and reviewed; `content.json` is built from them by `scripts/build_content.py` and bundled into the app. Fonts live in `Summa/Resources/Fonts`.
- `docs/decisions-log.md`: every choice Claude made without asking. Add to it whenever you decide something unattended.
- `scripts/`: text pipeline scripts. Raw downloads go in `scripts/raw/` and are never edited by hand.

## Rules
- iOS 18 and up. No server, no sign-in.
- One commit per ticket, ticket ID first: `SUM-07: ...`.
- A Summa day rolls over at 3 AM local, not midnight.
- Session clock counts everything inside the session (term cards and quizzes included) and pauses in the background. Smallest session is 5 minutes.
- A quote from the Summa is never stored as copied text. Store a pointer (passage, start, end).
- Screen Time lock code can only be tested on a real iPhone, not the simulator.
- The app takes testing launch arguments: `-resetStore YES`, `-inMemoryStore YES`, `-clockSpeed N`, `-summaNow yyyy-MM-ddTHH:mm:ss`.
- Colors, type and shared controls come from `Summa/Theme`. Follow `docs/summa-app-visual-direction.md`; the drawn screens are in `docs/screens/unpacked`.
- No AI features inside the app. AI only drafts content that people then check.
- Swift code in `Summa/` follows `AGENTS.md`. The approved exceptions are in `docs/agents-exceptions.md`.
