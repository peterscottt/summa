# PRD: Bring the Summa app target up to the AGENTS.md standards

Written 2026-11-30. Audit taken at commit `73252e5` on `unattended-build-1`. Line numbers below are from that commit and will drift as tickets land.

Standard: `AGENTS.md` (BZAN2165, "Updated: Week 14"), currently at `~/Downloads/AGENTS (5).md`.

## 1. Goal

Every Swift file in `Summa/` follows the "Code rules for this course" and "Modern SwiftUI guardrails" sections of AGENTS.md, with a short written list of approved exceptions. The app looks and behaves exactly as it does today. No feature changes.

Done means:
- The checks in section 7 all pass.
- 80 SummaKit unit tests and the full UI suite pass.
- Large-text screenshots match the baseline taken in STD-01.

## 2. Decisions Peter made (2026-11-30)

| # | Question | Answer |
|---|---|---|
| 1 | Scope | App target only (`Summa/`, 20 files). SummaKit and tests are touched only for banned APIs. |
| 2 | Strictness | Code rules and guardrails only. Features not on the "learned" list stay and are listed in section 4. |
| 3 | SummaKit package | Keep it. Approved exception. |
| 4 | Shared `AppModel` | Keep one shared `@Observable` AppModel passed with `.environment`. Approved exception, with an explanation written down. |
| 5 | One view per file | Split every view into its own file. |
| 6 | Helpers that return `some View` | Convert all of them to View structs in their own files. |
| 7 | Look of the app | Design wins. Custom buttons, custom tab bar and custom fonts stay. Approved exceptions. |
| 8 | Errors | Literal: `do / try / catch` and a `print("😡 ERROR: …")` on every failure. |
| 9 | Branch | New branch `agents-conformance` cut from `unattended-build-1`, own PR stacked on PR #1. |
| 10 | Ticket shape | Small rules across all files first, then one ticket per source file for the splits. |

## 3. Decisions made while writing this PRD (change any that are wrong)

- **Ticket prefix is `STD-`**, not `SUM-`, so numbers cannot collide with the build plan's remaining SUM tickets.
- **Views are renamed to end in `View` at the moment they are split** (`TermCard` → `TermCardView`), so each file is created once with its final name. UI tests find things by accessibility identifier, not type name, so renames do not touch tests.
- **Small shapes share one file**, `Summa/Theme/Shapes.swift`. AGENTS.md allows small related structs to share a file named for the group. A `Shape` is not a screen view.
- **`.navigationDestination(for:)` in the Book tab stays.** AGENTS.md says to use it only when asked. The Book tab drives its path from code (`model.bookPath`, the next and previous links), which `NavigationLink { } label: { }` cannot do. Listed as an exception with an explanation.
- **View-modifier helpers stay as `extension View` functions** (`summaLabel`, `opensTermCards`, `sidewaysSwipe`). They modify a view they are called on; they are not pieces of a long body. Listed as an exception.
- **Computed properties above `body` move below it too**, along with functions. AGENTS.md names only functions; moving both keeps one rule. If you want only functions moved, drop that part of STD-09.
- **Correction to a number quoted in the questions:** there are 26 helpers that return `some View`, not about 70. The first count included every `body`.

## 4. Approved exceptions (to be written into `docs/agents-exceptions.md` by STD-01)

| Rule in AGENTS.md | What Summa does | Why it stays |
|---|---|---|
| Buttons use `.buttonStyle(.glassProminent)` | `MainButtonStyle` and plain custom labels (34 uses) | Visual direction doc; glass needs iOS 26 and Summa targets iOS 18. |
| Tabs are `TabView { Tab(…) }` | Hand-built `SummaTabBar` | Visual direction doc. |
| Text styles, not fixed sizes | `Theme.display(_:)` and `Theme.serif(_:)` with sizes | Visual direction doc. `Font.custom(_:size:)` already scales with the user's text size; STD-29 confirms it with the large-text screenshots. |
| Each screen creates its own ViewModel; no sharing; no `@Bindable` | One `AppModel` in `.environment`, `@Bindable var model = model` in 3 places | The session, clock and store are shared by every tab. |
| No `@MainActor` on a ViewModel | `@MainActor` on `AppModel` | Stays unless `project.yml` already sets main-actor default isolation. STD-01 checks and records which. |
| `NavigationLink { } label: { }` only | `NavigationStack(path:)` + `.navigationDestination(for: BookRoute.self)` | See section 3. |
| No computed `some View` helpers | Three `extension View` modifier functions | See section 3. |
| Every type in the app project | `SummaKit` Swift package | Decision 3. |
| Swift Testing, never XCTest | `SummaUITests` uses XCTest | UI tests can only be written with XCTest's XCUITest. Unit tests already use Swift Testing. |
| Learned-list only | Generics (`LessonHeader<Center>`), `Shape` and `Path` drawing, `ButtonStyle`, `AttributedString`, `ScrollPosition`, `UserNotifications`, `DragGesture`, `Set`, `UserDefaults` for launch arguments | Decision 2. STD-01 lists each with a one-sentence explanation. |

Not a violation, noted so nobody "fixes" it: `foregroundColor` at `LessonText.swift:38, 77, 95` is the `AttributedString` attribute, not the deprecated view modifier. It has no `foregroundStyle` form.

## 5. Audit summary

Already clean in the app target: no `NavigationView`, `.cornerRadius`, `.tabItem`, `AnyView`, `UIScreen`, UIKit, `ObservableObject` family, `try!`, `fatalError`, `String(format:)`, force unwraps, non-private `@State`, or one-parameter `.onChange`.

| Rule | Hits | Where |
|---|---|---|
| Missing `return` in a computed property or returning function | about 43 | AppModel 13, TabBar 6, MasteryViews 6, Components 4, LessonText 3, ArticleText 2, BookViews 2, ReadingView 2, Theme 2, DoneView 1, SetupView 1, RoseWindow 1 |
| `try?` | 7 | RootView:49, AppModel:297, SetupView:75, TermCardsView:84, SettingsView:163, QuizView:146, MasteryViews:303 |
| Caught error with no `😡 ERROR:` print | 2 | SummaApp:11 (startup failure), SettingsView:174 (`Reminder.set`) |
| No `😡 ERROR:` print anywhere | 0 prints exist | whole target |
| `DispatchQueue` | 1 | BookViews:547 |
| `DateFormatter` | 1 | AppModel:90 |
| `.onTapGesture` used as a button | 1 | SettingsView:51 |
| `GeometryReader` with no explanation | 5 | TodayView:9, MapViews:61, MasteryViews:192, Components:177, Components:338 |
| Functions or computed properties above `body` | 20 | RootView 2, ArticleText 2, BookViews 2, MasteryViews 2, ReadingView 2, Components 4, TabBar 4, DoneView 1, SetupView 1 |
| Helpers returning `some View` | 26 | BookViews 9, MasteryViews 4, QuizView 3, TodayView 3, RootView 2, SettingsView 2, MapViews 1, TermCardsView 1, ArticleText 1 (line 73) |
| More than one View in a file | 12 files | Components 11, MasteryViews 5, MapViews 5, BookViews 4, DoneView 4, TabBar 4, SignupViews 3, RootView 2, SettingsView 2, TermCardsView 2 (plus nested) |
| Views not named `…View` | 27 | listed per ticket in Phase 2 |
| Data types living in a view file | 6 | `ScrollMetrics`, `Reminder`, `BookRoute`, `AppTab`, `ReadStatus`, `MapScreen` |
| Repeated program Strings | 4 + launch keys | `"primaryButton"` ×6, `"bookNext"` ×2, `"bookPrevious"` ×2, `"intention"` ×2, launch-argument keys in AppModel:83–96 |
| Label-form buttons to check for a VoiceOver title | 31 | all screens |
| SummaKit banned APIs | 3 | `String(format:)` ×2, `try?` ×1 |

## 6. Tickets

Rules for every ticket:
- One commit, message starts with the ticket ID (`STD-05: …`).
- No behaviour or visual change. If a ticket cannot be done without one, stop and log it in `docs/decisions-log.md`.
- After adding, moving or deleting a file: `xcodegen generate`.
- Build must pass. Run the UI test classes that cover the touched screens. Run the full UI suite only at the three phase gates (it takes about 9 minutes; never run two `xcodebuild` commands at once).
- Fable plans and checks; a Sonnet executor does each ticket.

### Phase 0: Setup

**STD-01 Branch, standard, exceptions, baseline**
- Cut `agents-conformance` from `unattended-build-1`.
- Copy the AGENTS file to the repo root as `AGENTS.md`, unedited.
- Write `docs/agents-exceptions.md` from section 4, including a short plain explanation of how `.environment` shares one `@Observable` object and what `@Bindable` does, and one sentence for each not-on-the-learned-list feature.
- Add one line to `CLAUDE.md` pointing at both files.
- Check `project.yml` for main-actor default isolation and record the result in the exceptions file.
- Baseline: run the unit tests and full UI suite, save the `LargeTextScreenshots` output to compare against in STD-29.

### Phase 1: Small rules, across all files

**STD-02 Write `return` everywhere**
Add `return` to every computed property and returning function that leaves it out (about 43, see section 5). Do not add `return` to `body`. One-line bodies become three lines.

**STD-03 Replace `try?` with `do / try / catch`**
The 7 sites in section 5. Each catch prints `😡 ERROR: ` plus what failed and the value involved (the pointer, the term id). Also add the print to the existing catches at SummaApp:11 and SettingsView:174. The two `Task.sleep` sites follow the AGENTS delay shape.
Check: turning notifications off in the Simulator and switching the reminder on still shows the "Notifications are turned off" note.

**STD-04 Silent guards**
Read each `guard` in the app target (41 of them). A guard that covers a real failure (missing bundle file, passage id not found at MasteryViews:386, article with no question at BookViews:457/477/522 and MasteryViews:393, a term link that is not a term at ArticleText:95) gets a `😡 ERROR:` print. A guard for a normal case (no next article, not focused, empty list) gets nothing. List in the commit message which were treated as which.

**STD-05 Remove `DispatchQueue`**
BookViews:547: replace `DispatchQueue.main.asyncAfter` with `Task { do { try await Task.sleep(for: .seconds(0.3)) … } catch { … } }`.
Check: `BookTests` UI tests; swipe between articles and confirm a tap straight after a swipe does not open a row.

**STD-06 Remove `DateFormatter`**
AppModel:90: parse the `-summaNow` launch argument with a `Date` parse strategy in local time instead. If the exact strategy name is uncertain, check Apple's documentation for `Date.ISO8601FormatStyle` before writing it.
Check: UI tests that pass `-summaNow` (the 3 AM rollover cases).

**STD-07 Reminder row becomes a real Button**
SettingsView:44–56: replace the `HStack` + `.onTapGesture` with a `Button` whose label is the same row. Keep the identifier `settingsReminder`, the label and the On/Off value.
Check: `AppShellTests` settings cases and `AccessibilityAuditTests`.

**STD-08 Magic Strings**
New file `Summa/App/AppStrings.swift` (a Swift File, because it describes data): `enum AccessibilityID: String` for identifiers used more than once in the app target, and `enum LaunchArgument: String` for the keys read in AppModel:83–96. Use `.rawValue` at each site. UI tests keep their own literal strings (out of scope).

**STD-09 Nothing but properties above `body`**
Move the 20 functions and computed properties in section 5 below the closing brace of `body`. Pure moves.

**STD-10 `GeometryReader`**
For each of the 5 sites: replace it only if a simpler modifier gives the identical result (`ProgressLine` and `MinutesBar` in Components are the likely ones). Otherwise keep it and add a one-sentence comment above it saying why the size is needed.
Check: large-text screenshots unchanged.

**STD-11 Every button has a title VoiceOver can read**
Go through the 31 label-form buttons. Each either gets a text title or already has an `.accessibilityLabel`. Custom shape labels stay (exception 1).
Check: `AccessibilityAuditTests`.

**STD-12 SummaKit: banned APIs only**
Replace the 2 `String(format:)` uses with `.formatted(…)` and the 1 `try?` with `do / try / catch`. Nothing else in SummaKit changes.
Check: `cd SummaKit && swift test` (80 pass).

**Gate 1:** full UI suite.

### Phase 2: One view per file, helpers become views

Each ticket: move each type to the file named below, rename where shown, turn each listed helper into a View struct with a `let` for each value it shows, keep every `ForEach` in the calling view, delete the old file when empty. New folders are under `Summa/Screens/` unless marked Theme.

**STD-13 `Theme/Shapes.swift`**
Collect the small shapes into one file and drop `private` where another file now needs them: `Diamond`, `InsetDiamond` and the `Diamond: InsettableShape` extension, `ArrowShape`, `CloseShape`, `Chevron`, `ChevronVertical`, `TabIcon`, `Ribbon`, `CheckShape`, `CrossShape`, `SearchGlass`, `PersonIcon`, `SteppedFrame`. Done first so later splits can see them.

**STD-14 `Theme/Components.swift`, part 1**
`SectionLabel` → `SectionLabelView`, `LocationLine` → `LocationLineView`, `StepDiamonds` → `StepDiamondsView`, `ArrowLabel` → `ArrowLabelView`, `ProgressLine` → `ProgressLineView`, `PullQuote` → `PullQuoteView`. One file each in `Theme/`.

**STD-15 `Theme/Components.swift`, part 2**
`MainButtonStyle` → `Theme/MainButtonStyle.swift`, its nested `Face` → `MainButtonFaceView`. `LessonHeader` → `LessonHeaderView`, `PinnedBottom` → `PinnedBottomView`, `TilePattern` → `TilePatternView`, `MinutesBar` → `MinutesBarView`. Delete `Components.swift`.

**STD-16 `Theme/TabBar.swift`**
`AppTab` → `App/AppTab.swift`. `ReadStatus` → `App/ReadStatus.swift`. `SummaTabBar` → `SummaTabBarView`, `StatusDiamond` → `StatusDiamondView`, `BackLink` → `BackLinkView`, `BookmarkButton` → `BookmarkButtonView`. Delete `TabBar.swift`.

**STD-17 `RootView.swift`**
`SessionFlowView` → `Session/SessionFlowView.swift`. Helpers `lessonQuestion` → `LessonQuestionView`, `reviewQuestion` → `ReviewQuestionView`.

**STD-18 `TodayView.swift`**
Helpers `content` → `TodayContentView`, `footer` → `TodayFooterView`, `sectionFinished` → `SectionFinishedView`.

**STD-19 `SetupView.swift`, `ReadingView.swift`, `TermCardsView.swift`**
`ScrollMetrics` → `Session/ScrollMetrics.swift`. `TermCard` → `TermCardView`. Helper `cardArea` → `TermCardAreaView`. `SetupView` needs no split.

**STD-20 `QuizView.swift`**
Helpers `choices` → `QuizChoicesView`, `feedback` → `QuizFeedbackView`, `answerRow` → `AnswerRowView` (the `RowStyle` enum moves inside it).
Check: `SessionFlowTests`.

**STD-21 `DoneView.swift`**
`HandoffView`, `DoneView`, `StreakWindow` → `StreakWindowView`, `WeekRow` → `WeekRowView`. One file each.

**STD-22 `SignupViews.swift`**
`SignupFlowView`, `WelcomeView`, `PaceView`. One file each. Delete `SignupViews.swift`.

**STD-23 `SettingsView.swift`**
`SquareSwitch` → `SquareSwitchView`. `Reminder` → `Settings/Reminder.swift`. Helpers `divider` → `SettingsDividerView`, `row` → `SettingsRowView`.

**STD-24 `ArticleText.swift`, `Theme/RoseWindow.swift`**
`ArticleText` → `ArticleTextView` (nested `Part` enum stays inside). The helper at line 73 that returns a `ForEach` → `ParagraphsView`, with the `ForEach` kept in the caller. `RoseWindow` → `RoseWindowView`.

**STD-25 `BookViews.swift`, contents screen**
`BookRoute` → `Book/BookRoute.swift`. `BookTab` → `BookTabView`. `BookContentsView` to its own file. Helpers `searchField` → `BookSearchFieldView`, `searchResults` → `BookSearchResultsView`, `bookmarks` → `BookmarksView`, `bookmarkRow` → `BookmarkRowView`, `parts` → `BookPartsView`, `questionRow` → `BookQuestionRowView`.
Check: `BookTests`.

**STD-26 `BookViews.swift`, question and article screens**
`BookQuestionView` and `BookArticleView` to their own files. Helpers `articleRow` → `BookArticleRowView`, `neighbours` → `QuestionNeighboursView`, `articleNeighbours` → `ArticleNeighboursView`. `sidewaysSwipe` → `Book/SidewaysSwipe.swift`. Delete `BookViews.swift`.
Check: `BookTests`.

**STD-27 `MapViews.swift`**
`MapScreen` stays inside `MapTabView` (used by that one view). `MapTab` → `MapTabView`, `MapWallView`, `CathedralWall` → `CathedralWallView` (nested `Row` stays inside), `TreatiseView`, `TreatiseWindow` → `TreatiseWindowView`. Helper `questionRow` → `TreatiseQuestionRowView`. Delete `MapViews.swift`.

**STD-28 `MasteryViews.swift`**
`MasteryTab` → `MasteryTabView`, `MasteryTreeView`, `ConceptDiamond` → `ConceptDiamondView`, `SkillTree` → `SkillTreeView`, `ConceptView`. Helpers `legend` → `MasteryLegendView`, `legendItem` → `MasteryLegendItemView`, `lineage` → `ConceptLineageView`, `lineageRow` → `ConceptLineageRowView`. The `MasteryLevel` and `String` extensions → `Mastery/MasteryNames.swift`. Delete `MasteryViews.swift`.
Check: `MasteryTests`.

**Gate 2:** full UI suite.

### Phase 3: Close

**STD-29 Final sweep and PR**
- Run the checks in section 7 and fix any stragglers.
- Compare `LargeTextScreenshots` output with the STD-01 baseline; any difference is a bug in an earlier ticket.
- Update the Layout section of `CLAUDE.md` for the new folders, add a short entry to `docs/decisions-log.md`, run `graphify update .` if the repo has a graph.
- **Gate 3:** unit tests and full UI suite.
- Push and open the PR against `unattended-build-1`.

## 7. Final checks

Each of these, run from the repo root, must print nothing:

```bash
grep -rnE 'try\?|try!|DispatchQueue|DateFormatter|NumberFormatter|String\(format|\.onTapGesture|NavigationView|\.cornerRadius\(|\.tabItem|AnyView|UIScreen' Summa
```

```bash
grep -rnE '(var|func) [a-zA-Z]+[^=]*(: some View|-> some View)' Summa | grep -vE 'var body|makeBody|summaLabel|opensTermCards|sidewaysSwipe'
```

```bash
grep -rnE 'String\(format|try\?' SummaKit/Sources
```

And by reading:
- Every file with a `View` struct holds exactly one, and the file is named for it.
- Every `catch` and every failure `guard` prints a line starting `😡 ERROR: `.
- Every `GeometryReader` left has a one-sentence comment above it.
- `grep -rn 'foregroundColor' Summa` shows only the three `AttributedString` lines in `LessonText.swift`.

## 8. Out of scope

- SummaKit beyond STD-12 (its 30 `Sendable` / `@MainActor` uses, `public` API, file layout).
- All test files (the 8 force unwraps and 1 `UIScreen` in tests stay).
- Python scripts, content JSON, docs.
- Any change to how the app looks or works.
- The "How to work with me" section of AGENTS.md (the 😎 opener, plan-then-"go", per-line explanations). Those are rules for a chat, not for code.

## 9. Risks

- **Phase 2 is about 60 new files.** A view that moves files loses access to anything `private` in the old file. The compiler catches every case; the fix is to drop `private`, never to copy code.
- **Helpers that read `@State` from their parent** (search text in Book, the selected answer in Quiz) need that value passed in as a `let`, or as a `@Binding` if the helper changes it. `@Binding` is not on the learned list; STD-01's exceptions file should explain it in one sentence.
- **PR #1 is still open.** If it changes before this lands, rebase `agents-conformance` onto it before Phase 2, because file moves conflict badly.
- **Nothing is tested on iOS 18** (no iOS 18 simulator runtime on this Mac). Same as today.
