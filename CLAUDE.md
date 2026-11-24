# Summa App

Offline-first iPhone app that serves the Summa Theologiae as daily lessons with a Screen Time lock. The v1 plan is `docs/summa-app-build-plan.md`. Where it disagrees with `docs/summa-app-concept.md`, the concept doc wins.

## Layout
- `project.yml`: XcodeGen. Run `xcodegen generate` after changing it. `Summa.xcodeproj` is not committed.
- `Summa/`: SwiftUI app target (screens, navigation, theme).
- `SummaKit/`: Swift package for logic (content models, session engine, clock, day boundary). Test with `cd SummaKit && swift test`.
- `Content/`: bundled content JSON and fonts.
- `scripts/`: text pipeline scripts. Raw downloads go in `scripts/raw/` and are never edited by hand.

## Rules
- iOS 18 and up. No server, no sign-in.
- One commit per ticket, ticket ID first: `SUM-07: ...`.
- A Summa day rolls over at 3 AM local, not midnight.
- Session clock counts everything inside the session (term cards and quizzes included) and pauses in the background. Smallest session is 5 minutes.
- A quote from the Summa is never stored as copied text. Store a pointer (passage, start, end).
- Screen Time lock code can only be tested on a real iPhone, not the simulator.
- No AI features inside the app. AI only drafts content that people then check.
