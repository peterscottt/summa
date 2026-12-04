# PRD: Swap untaught techniques in Summa for class techniques

**CLS-01 baseline (2026-12-04, 00:45 to 01:05, branch `class-techniques` cut from `claude/firestore-aaba55` at `f88b03a`, iPhone 18 Pro simulator, AC power):** SummaKit 85 passed. Emulator tests 15 passed in 2 suites. UI suite 29 run, 0 failed, with the large-text screenshots taken (16 images, kept in `build/screenshots-baseline`, which is not in Git).

Written 2026-12-03. Based on the audit in `Summa untaught techniques audit.md`, taken from the Firestore branch as it sat on disk in `~/summa/.claude/worktrees/firestore-aaba55`. Line numbers are from that copy and will drift as tickets land.

Standard: `AGENTS.md` (BZAN2165, "Updated: Week 14") and the 12 slide decks in `~/Downloads/Swift final project context`.

**Status (2026-12-04):** CLS-01 to CLS-16 and CLS-23 are built on branch `class-techniques`, one commit per ticket. CLS-17 to CLS-22 are not started (decision 8). The final gate passed: SummaKit 85, emulator tests 15, UI suite 28 run with 0 failures. What was decided along the way, and what was not tested by hand, is in `docs/decisions-log.md` under 2026-12-04. Line numbers below are from before the work and no longer match.

## 1. Goal

Where a technique from class can do the same job as a technique the AI chose, use the class one. Where none can, leave the code alone and make sure it is written down and explained.

Done means:
- Every ticket in Phases 0 to 2 is merged, or struck out here with a reason.
- `docs/agents-exceptions.md` names every untaught technique still in the app.
- The SummaKit unit tests, the emulator tests and the full UI suite pass.
- Peter can explain each file he plans to show.

This PRD changes how a few controls look. That reverses part of the 2026-11-30 decision "Design wins." Peter approved the change in section 2.

## 2. Decisions Peter made (2026-12-03)

| # | Question | Answer |
|---|---|---|
| 1 | Does "Design wins" still hold for small controls? | Split it. Design wins for the buttons, tab bar and fonts. Built-in controls win for the switch, the minutes bar, the icons and the sheets. |
| 2 | Raise the iOS target from 18 to 26? | No. Stay on 18. Glass buttons and `Button(role: .confirm)` stay out of scope. **Changed 2026-12-04: Yes, raise to 26.** |
| 3 | When does this work happen? | All after the showcase (Friday 2026-12-04, 3 PM). No code changes before it. |
| 4 | Delete the swipe gestures? | Yes. The decks teach `.swipeActions` (swipe a list row to delete), not `DragGesture`. Buttons already do each job. |
| 5 | Minutes bar | `Slider`. If the UI tests turn flaky, fall back to `Stepper` as CLS-13 says. |
| 6 | Citation search | Rewrite with `split`. The feature stays. |
| 7 | The 80 or so one-line loops | Rewrite the four hardest. Learn the rest. |
| 8 | Phase 3 optional swaps (CLS-17 to CLS-22) | Skip for now. Decide after Phases 1 and 2 are seen. **Changed 2026-12-04: do CLS-17, 18, 19, 20 and 22 on branch `class-techniques-2`. CLS-21 (the Book's navigation bar) is still not started.** |

What these answers mean for the tickets:
- CLS-01 to CLS-16 and CLS-23 are in scope.
- CLS-17 to CLS-22 are out of scope until Peter says otherwise.
- Nothing starts before the showcase.

## 3. Decisions made while writing this PRD (change any that are wrong)

- **Ticket prefix is `CLS-`** so numbers cannot collide with `SUM-`, `STD-` or `FS-`.
- **New branch `class-techniques`, cut from `claude/firestore-aaba55`.** The Firestore branch has more code, so fixing it there fixes both. If you demo `agents-conformance` instead, cut from that and skip the tickets that touch sign-in, profile or Firestore files.
- **The drawn `Diamond` stays.** It is used about 40 times with dashed, inset and scaled forms that an SF Symbol cannot do. Nine other shapes are swapped.
- **`.sheet(item:)` stays.** The class version (`.sheet(isPresented:)` plus an `.onChange`) is longer, easier to get wrong, and loses the half-height card. It goes in the exceptions doc instead.
- **`final` stays.** It is one harmless word.
- **Each ticket that changes a control also updates the UI tests that tap it**, in the same commit.
- **This PRD may change how things look.** The STD PRD forbade that. Here a ticket says so when it does.

## 4. What stays, and why

These were flagged in the audit and are not being changed. Each must be in `docs/agents-exceptions.md` after CLS-02.

| Technique | Audit flag | Why it stays |
|---|---|---|
| One shared `AppModel`, `@Bindable` | A1, A2 | The session, clock and saved data are shared by every tab. |
| `SummaKit` package, `public`, `private(set)` | A4 | Logic tests run in seconds without the Simulator. |
| XcodeGen | A5 | Stays, but CLS-09 adds a README so a fresh clone can be opened. |
| `UserStoring` protocol and two stores | A6 | The UI tests need a store with no account and no network. |
| Functions kept in properties | A7 | Reusable views such as the header and back link depend on them. |
| Launch arguments, `#if DEBUG` | A8 | Tests need them. |
| Enums that carry values, `case let`, `inout` | A9 | The session engine is built on them. |
| `JSONEncoder` | A10 | Saves the lesson so a closed app reopens in place. |
| `scenePhase`, `Task.isCancelled` | A11 | Nothing from class can pause the clock in the background. |
| `NavigationStack(path:)` | B1 | Next, Previous and jumps into the Book are done in code. |
| `.sheet(item:)`, `.id()` | B3, B6 | See section 3. `.id()` resets a screen's state between quiz questions. |
| `Canvas`, `Path`, the `Diamond` shape, geometry math | C1, C2, D13 | The rose window and skill tree are drawn from data. |
| `GeometryReader` in `TodayView` and `SkillTreeView` | C3 | Each needs a real width. Each has a comment. |
| `@Binding` | C5 | Split-off child views must change a parent's value. |
| Custom `ButtonStyle`, fixed font sizes | C7 | Decisions 1 and 2: design wins for buttons and fonts, and the target stays on iOS 18. |
| Scroll tracking with `onScrollGeometryChange` | C11 | Unlocks Next only at the end of the text. |
| `AttributedString`, `OpenURLAction` | C13 | The only way to make single words tappable. |
| Accessibility modifiers | C15 | Drawn shapes have no text for VoiceOver. |
| `Set`, dictionary tools, custom errors, protocol conformances, extensions, dates, files, Unicode scalars | D2, D4 to D8, D10 | Each follows from a rule of the app. |
| The Firestore store, Delete Account, emulator setup, Security Rules | E1 to E6 | Private per-reader data cannot use `@FirestoreQuery`. |
| XCTest UI tests, Swift Testing extras | F1, F2 | UI tests can only be written with XCTest. |

## 5. What changes

| Ticket | Change | Untaught code removed | Looks different? |
|---|---|---|---|
| CLS-03 | Delete unused `ScrollPosition` | 1 type | No |
| CLS-04 | `.enumerated()` to ranges | `.enumerated()`, `\.offset` | No |
| CLS-05 | Named tuple to a struct | Tuples in the app target's API | No |
| CLS-06 | Use `capitalizedFirst` in one place | A repeated line | No |
| CLS-07 | Tests: no `try?`, no `!` | 6 `try?`, 9 `!` | No |
| CLS-08 | SummaKit: write `return` | About 35 implicit returns | No |
| CLS-09 | README: how to open the project | None. Fixes a trap. | No |
| CLS-10 | Custom switch to `Toggle` | 1 view, 10 accessibility lines | Yes, slightly |
| CLS-11 | `.fullScreenCover` to `.sheet` | 1 modifier | Yes, slightly |
| CLS-12 | Delete swipe gestures | `DragGesture`, `simultaneousGesture`, 1 file | No |
| CLS-13 | Minutes bar to `Slider` | `GeometryReader`, `DragGesture`, `@unknown default`, adjustable action | Yes |
| CLS-14 | Nine drawn icons to SF Symbols | About 110 lines of `Path` | Yes, slightly |
| CLS-15 | Regular expression to `split` | `NSRegularExpression`, `NSRange` | No |
| CLS-16 | Four chains to `for` loops | 4 hard lines | No |

## 6. Tickets

Rules for every ticket:
- One commit, message starts with the ticket ID (`CLS-05: …`).
- After adding, moving or deleting a file: `xcodegen generate`.
- The build must pass. Run the UI test classes that cover the touched screens. Run the full UI suite only at the gates. Never run two `xcodebuild` commands at once.
- Keep the Mac plugged in for every test run. A sleeping Mac has failed runs before.
- Pick the simulator by id, not by name.
- If a ticket cannot be done as written, stop and log it in `docs/decisions-log.md`.

### Phase 0: Setup

**CLS-01 Branch and baseline**
- Confirm FS-11 is committed on `claude/firestore-aaba55`. The decisions log says Gate 2 passed at `9dea78a`. Check `git status` is clean.
- Cut `class-techniques` from it.
- Run `cd SummaKit && swift test`, the emulator tests and the full UI suite once. Write the three pass counts at the top of this file.
- Take the large-text screenshots (`LargeTextScreenshots`) into a baseline folder.

**CLS-02 Finish the exceptions file**
- Add every technique in section 4, and every one in Part 3 of the audit, to `docs/agents-exceptions.md`, with one plain sentence each. The text is already written in `Summa non-class techniques explained.md`.
- Docs only. No code.

### Phase 1: No change to how the app looks

**CLS-03 Delete the unused `ScrollPosition`**
- `ReadingView.swift:13`: delete `@State private var position = ScrollPosition(edge: .top)`.
- `ReadingView.swift:44`: delete `.scrollPosition($position)`.
- Check: `SessionFlowTests`. The Next button must still appear only after scrolling to the end.

**CLS-04 `.enumerated()` becomes a range**
- In `ForEach`: `ParagraphsView.swift:18`, `QuizChoicesView.swift:11`, `QuizFeedbackView.swift:30`, `WeekRowView.swift:10`, `LocationLineView.swift:10`. Use the shape already in `StepDiamondsView.swift:13`:
  ```swift
  ForEach(0..<question.options.count, id: \.self) { optionIndex in
      let option = question.options[optionIndex]
  ```
- In `for` loops: `ArticleTextView.swift:67`, `CathedralWallView.swift:61`, `TreatiseWindowView.swift:28`, `LessonText.swift:26` and `:87`. Use `for index in 0..<items.count`.
- Leave `Mastery.swift:71` and `:81` in SummaKit. They sort by the pair and would need a larger rewrite.
- Check: `SessionFlowTests`, `MasteryTests`, `AccessibilityAuditTests`, and the large-text screenshots against the baseline.

**CLS-05 The named tuple becomes a struct**
- New Swift File `Summa/Screens/Book/BookTarget.swift` (a data type, so not a SwiftUI View file):
  ```swift
  struct BookTarget {
      var route: BookRoute
      var label: String
  }
  ```
- `AppModel+BookNavigation.swift:15` returns `BookTarget?`. Lines 29 and 34 build one. Line 37 takes one.
- Callers need no change: `ArticleNeighboursView.swift:10-11`, `BookArticleView.swift:63-64`.
- The private tuples inside `LessonText.swift` stay. Nothing outside that file sees them.
- Check: `BookTests`.

**CLS-06 Use `capitalizedFirst` where it is repeated by hand**
- `TermCardView.swift:25`: replace `term.english.prefix(1).uppercased() + term.english.dropFirst()` with `term.english.capitalizedFirst`.
- Check: build, and the term card screenshot.

**CLS-07 Course rules in the tests**
- `try?` to `do / try / catch` with a `😡 ERROR:` print: `LargeTextScreenshots.swift:22` and `:30`, `LocalUserStoreTests.swift:149`, `:185`, `:195`, `:205`.
- `private var app: XCUIApplication!` in 7 UI test classes becomes `private let app = XCUIApplication()`, and the `app = XCUIApplication()` line in each `setUp` goes.
- `SummaDayTests.swift:7` and `:22`: replace the two `!` with `try #require(…)` and mark the helpers `throws`.
- `EmulatorSupport.swift:31`: add a `😡 ERROR:` print in the `catch`.
- Check: every test target still passes. This must print nothing:
  ```bash
  grep -rnE '\btry\? |XCUIApplication!' SummaKit/Tests SummaTests SummaUITests
  ```

**CLS-08 Write `return` in SummaKit**
- About 35 one-line functions and computed properties leave it out, for example `ContentStore.swift:141-143` and `SessionEngine.swift:70-90`.
- Pure edits. No logic change.
- Check: `cd SummaKit && swift test`.

**CLS-09 A README that says how to open the project**
- New `README.md` at the repo root: what Summa is in two lines, then the three steps a fresh clone needs (install XcodeGen, run `xcodegen generate`, add `GoogleService-Info.plist` to both `Summa/` folders), then how to run the tests.
- Docs only.

**Gate 1:** SummaKit tests, emulator tests, full UI suite. Compare the large-text screenshots with the CLS-01 baseline. They should match.

### Phase 2: Built-in controls (small visible changes)

**CLS-10 The custom switch becomes a `Toggle`**
- `ProfileView.swift:41-57` becomes:
  ```swift
  Toggle("Share my streak and progress", isOn: $profile.showsProgress)
      .font(Theme.serif(17))
      .tint(Theme.green)
      .accessibilityIdentifier("profileShare")
  ```
- `SettingsView.swift:58-74` becomes a `Toggle("Daily reminder", isOn: $reminderOn)` with the same font and tint, plus:
  ```swift
  .onChange(of: reminderOn) {
      setReminder(on: reminderOn)
  }
  ```
  `setReminder` sets `reminderOn` itself when permission is refused. Make sure that does not call it a second time in a loop: compare before setting.
- Delete `SquareSwitchView.swift`.
- Tests: `ProfileTests.swift:109-125` reads `app.buttons["profileShare"].value` as `"On"` or `"Off"`. A `Toggle` is found with `app.switches["profileShare"]` and its value is `"1"` or `"0"`.
- Looks different: a round iOS switch replaces the square one.
- Check: `ProfileTests`, `AppShellTests`, `AccessibilityAuditTests`.

**CLS-11 `.fullScreenCover` becomes `.sheet`**
- `SettingsView.swift:130` and `:142`: change the word.
- Looks different: the pace and profile screens slide up as cards and can be swiped down.
- Check: `AppShellTests.testSettingsChangeTextSizeAndPace`, `ProfileTests`. Make sure a swipe-down on the profile sheet acts like Cancel.

**CLS-12 Delete the swipe gestures**
- Delete `Summa/Screens/Book/SidewaysSwipe.swift`.
- `BookArticleView.swift:62-65`: delete the `.sidewaysSwipe(…)` call.
- `BookQuestionView.swift`: delete `swiping` (line 8), the `if !swiping` test (line 40) and the `.sidewaysSwipe(…)` call (lines 53-57).
- `TermCardsView.swift:39-45`: delete the `.gesture(…)`.
- Tests: delete `BookTests.testSwipingMovesBetweenArticlesAndQuestions`.
- Docs: in `docs/summa-app-concept.md:248`, answer the open question with "by button."
- Check: `BookTests`, `SessionFlowTests`.

**CLS-13 The minutes bar becomes a `Slider`**
- `MinutesBarView.swift` body becomes:
  ```swift
  Slider(value: $minutes, in: Double(range.lowerBound)...Double(range.upperBound), step: 5)
      .tint(Theme.green)
      .accessibilityIdentifier("minutesBar")
      .accessibilityLabel("Minutes today")
  ```
  `minutes` becomes a `Double` binding. `step:` is one label not on the learned list. Say so in the exceptions file.
- `SetupView.swift:13` and `PaceView.swift:12`: `minutes` becomes `0.0` and `15.0`. Show it with `Int(minutes)`. Pass `Int(minutes)` to `model.begin` and `onDone`.
- The `GeometryReader`, the `DragGesture`, the hand-written adjustable action and `@unknown default` all go.
- Tests: five files tap the bar by position (`AppShellTests`, `SessionFlowTests`, `MasteryTests`, `AccessibilityAuditTests`, `LargeTextScreenshots`). Each becomes:
  ```swift
  app.sliders["minutesBar"].adjust(toNormalizedSliderPosition: 5.0 / 60)
  ```
- Risk: `adjust(toNormalizedSliderPosition:)` is not exact. A test that asks for 5 minutes may get 10. If the tests turn flaky after two tries, stop, log it, and use a `Stepper` instead, which tests can tap one step at a time.
- Looks different: a round thumb replaces the diamond.
- Check: all five test files above.

**CLS-14 Nine drawn icons become SF Symbols**
- Replace the shape inside each existing label with `Image(systemName:)`. Keep the `.frame`, the color and the button's text title or accessibility label.

  | Shape | Symbol | Uses to change |
  |---|---|---|
  | `Chevron()` | `chevron.right` | `ArticleNeighboursView`, `QuestionNeighboursView`, `MasteryTreeView`, `SettingsRowView` |
  | `Chevron(pointsLeft: true)` | `chevron.left` | `BackLinkView`, `PaceView`, `TodayView`, both neighbour views |
  | `ChevronVertical` | `chevron.down` / `chevron.up` | `BookPartsView` |
  | `CloseShape` | `xmark` | `LessonHeaderView` |
  | `CrossShape` | `xmark` | `AnswerRowView`, `QuizFeedbackView`, `BookSearchFieldView` |
  | `CheckShape` | `checkmark` | `AnswerRowView`, `QuizFeedbackView` |
  | `ArrowShape` | `arrow.right` | `ArrowLabelView` |
  | `Ribbon` | `bookmark` / `bookmark.fill` | `BookmarkButtonView` |
  | `SearchGlass` | `magnifyingglass` | `BookSearchFieldView` |
  | `PersonIcon` | `person.circle` | `MapWallView` |

- Check each symbol name in the SF Symbols app first. I did not verify them against this Xcode.
- Delete the nine structs from `Shapes.swift`. `Diamond`, `InsetDiamond`, `TabIcon` and `SteppedFrame` stay.
- Looks different: Apple's icons are a little heavier than the drawn lines.
- Check: full UI suite, `AccessibilityAuditTests`, and the screenshots by eye.

**Gate 2:** same as Gate 1. The screenshots will differ on purpose. Look at every one.

### Phase 3: Harder swaps

**CLS-15 The regular expression becomes `split`**
- Rewrite `BookSearch.citation(_:)` in `BookSearch.swift:23-42`:
  ```swift
  var cleaned = query.uppercased()
  for word in ["QUESTION", "ARTICLE", "ART", ",", "."] {
      cleaned = cleaned.replacingOccurrences(of: word, with: " ")
  }
  let pieces = cleaned.split(separator: " ")
  ```
  Then: the first piece must be one of `I`, `I-II`, `II-II`, `III`. A piece that starts with `Q` or `A` followed by digits has the letter dropped. The second piece must turn into an `Int`. The third may.
- `split(separator:)` is one call not on the learned list. It is already used in `SummaDay+Math.swift:13`.
- Check: `cd SummaKit && swift test`. `BookTests.swift:56-70` has six citations that must be read and four that must not ("I am", "happiness", "II 3", ""). All ten must still pass. If one cannot be made to pass, stop and log it.

**CLS-16 Four chains become `for` loops**
- `ReviewQueue.swift:47-51` (filter, sort by a pair, prefix, map).
- `AppModel.swift:195` (filter, then map, into a `Set`).
- `AppModel.swift:237-239` (`reduce`).
- `ContentStore.swift:201-202` (filter, map, into a `Set`, then filter again).
- Keep `.sorted` where order matters. There is no taught way to sort.
- Check: `swift test`, then `SessionFlowTests.testMissedQuestionsComeBackAtTheStartOfTheNextSession`.

**Not in scope (decision 8).** Listed so they are not lost. Each is its own ticket and changes a whole screen.
- CLS-17: `LessonHeaderView` takes step data instead of a generic view slot (audit C6).
- CLS-18: Settings opens as a `.sheet`. The Map tab uses `NavigationStack` and `NavigationLink { } label: { }` (audit A12).
- CLS-19: hand-built rows become `List { ForEach }` with `.listStyle(.plain)` in the Book, Treatise, Concept and Settings screens (audit C8).
- CLS-20: `TabView { Tab(…) }` replaces `SummaTabBarView` (audit A13).
- CLS-21: show the navigation bar in the Book, use `.navigationTitle` and the system back button, and use `.searchable` (audit B2, C10).
- CLS-22: `.buttonStyle(.glassProminent)` and `Button(role: .confirm)` (audit C7, B5). Needs decision 2 to be Yes.

### Phase 4: Close

**CLS-23 Documents and pull request**
- Update `docs/agents-exceptions.md`: remove what was swapped, keep what stayed.
- Add one line to `docs/decisions-log.md` for every choice made without asking.
- Full gate once more.
- Push `class-techniques` and open a pull request against the Firestore branch.

## 7. Final checks

Run from the repo root. Each must print nothing once the matching ticket has landed.

```bash
# CLS-03
grep -rn 'ScrollPosition' Summa
# CLS-04
grep -rn 'enumerated()' Summa
# CLS-07
grep -rnE '\btry\? |XCUIApplication!' SummaKit/Tests SummaTests SummaUITests
# CLS-10, CLS-11, CLS-12
grep -rnE 'SquareSwitchView|fullScreenCover|DragGesture|sidewaysSwipe' Summa
# CLS-14
grep -rnE 'Chevron|CloseShape|CrossShape|CheckShape|ArrowShape|Ribbon\(\)|SearchGlass|PersonIcon' Summa
# CLS-15
grep -rn 'NSRegularExpression' SummaKit/Sources
```

After CLS-13, this should show only `TodayView` and `SkillTreeView`:

```bash
grep -rln 'GeometryReader' Summa
```

And by reading:
- Every technique in section 4 has a line in `docs/agents-exceptions.md`.
- The checks in section 7 of the STD PRD still pass. Nothing here should bring back a banned API.

## 8. Out of scope

- The shared `AppModel`, the session engine, the Firestore store and the `Canvas` drawings.
- Raising the iOS target, unless decision 2 changes.
- Any new feature, including the Scripture lookup screen from the earlier plan.
- Testing against the real Firebase project. That is still not done and is its own job.
- The Screen Time lock.
- Python scripts and content JSON.

## 9. Risks

- **The showcase is Friday at 3 PM.** Decision 3: no ticket starts before it.
- **The app's look is part of what you are showing.** Phase 2 trades some of that look for built-in controls. Look at the screenshots before you merge.
- **Slider tests can be inexact** (CLS-13). There is a fallback in the ticket.
- **SF Symbol names are unverified** (CLS-14).
- **The `Toggle` and `setReminder` can loop** (CLS-10) if the `.onChange` is written carelessly.
- **I could not run git in the worktree from this chat**, so I have not confirmed which commits are on the branch. CLS-01 checks.
- **Nothing here has been built.** Line numbers come from reading the files, not from compiling.
- **Nothing is tested on iOS 18.** Same as today.
