# PRD: Code changes to take Summa from about 7.5 toward 9

Written 2026-12-07, from `main` at `d347507` (after pull request 12). Line counts and file counts are from that commit and will drift.

Standard: `AGENTS.md` (BZAN2165, "Updated: Week 14") and `docs/class-techniques-prd.md`.

**Status (2026-12-07, afternoon):** CLS-27, CLS-30 and the Settings half of CLS-18 are built. The Map half of CLS-18 is struck out (the Map tab opens three screens deep, which needs the untaught path form). CLS-21 is built but parked unfinished on branch `cls-21-book-bar-wip`. CLS-31 and CLS-33 are not started. Details are in `docs/decisions-log.md` under 2026-12-07.

## 1. Scope

Peter's answers on 2026-12-07:
- There is no rubric. The score is Fable's own reading of `AGENTS.md`.
- Code changes only: swaps to class techniques, and deletions. Peter does not need to show or walk through the code, so the walkthrough and the hand-test checklist from the first draft are dropped.

| Area | Now | After this PRD | What moves it |
|---|---|---|---|
| Banned APIs and code rules | 9.5 | 9.5 | Nothing to do. Every check prints zero. |
| Class-techniques PRD | 8.5 | 9.5 | CLS-18 and CLS-21, the last two tickets never built. |
| Course shapes | 6 | 7.5 | The same two tickets: Settings, the back link and the search box become built-in ones. |
| Amount of untaught code | 6 | 7 | CLS-30 and CLS-31: less code, and fewer hard lines. |
| Tests and docs | 9 | 9 | The suite stays green after each ticket. |

With the walkthrough gone, Fable's estimate for the whole is about 8.5, not 9. The gap is the shared `AppModel`, the store class and the drawings, which section 4 leaves alone on purpose.

## 2. Decisions Peter must make

| # | Question | Fable's suggestion |
|---|---|---|
| 1 | CLS-21 changes the look of the Book tab the most: Apple's title bar and search field replace the drawn ones, and the title is no longer in Gloock. Do it? | Yes. It removes two hand-built views and the hidden navigation bar. |
| 2 | CLS-18: Settings as a `.sheet`. Peter said yes on 2026-12-04; it was never built. Still yes? | Yes. |
| 3 | CLS-31: how many one-line chains to rewrite as `for` loops? | The hardest ten, chosen after the list is made. |

## 3. Tickets

Rules for every ticket (the same as `docs/class-techniques-prd.md`):
- One commit, message starts with the ticket ID.
- Fable gives a short plan and waits for "go" before each ticket's code, as `AGENTS.md` says.
- After adding, moving or deleting a file: `xcodegen generate`, and commit the regenerated `Summa.xcodeproj`.
- Tests run from `~/summa-tests`, simulator picked by id, one `xcodebuild` at a time, Mac kept awake. A ticket that changes a control changes the UI tests that tap it, committed in `~/summa-tests`.
- If a ticket cannot be done as written, stop and log it in `docs/decisions-log.md`.

**CLS-27 Bring the exceptions file up to date** (done)
- `docs/agents-exceptions.md` lists the glass-button sizing, the bookmarks list modifiers, and a group of small one-word techniques.

**CLS-30 Delete code nothing uses**
- Step 1, no changes: list every view, function, property and `Theme` value in `Summa/` that nothing else refers to.
- Step 1 result (2026-12-07): a script listed every declared name in `Summa/` that appears nowhere else in `Summa/`. It found five that are truly unused, about 16 lines with their comments:
  - `Theme.greenEdge` and `Theme.eggshellEdge` (`Theme.swift`): edges of the old 3D button, deleted in CLS-22.
  - `Theme.readingFont` and `Theme.readingLineSpacing` (`Theme.swift`): the views write `Theme.serif(18)` and `.lineSpacing(5)` themselves.
  - `AppModel.setTextSizeStep(_:)` (`AppModel.swift`): both callers use `cycleTextSize()`.
- Not unused, though the script flagged them: the content models' `Codable` properties and cases (filled from `content.json`), `SummaDay.description` and `Diamond.inset` (called by Swift itself), and `SummaApp`.
- Limit: the script matches names as whole words. A name that is unused but shares its spelling with something else would be missed. No whole view file is unused.
- Step 2: Peter sees the list and says "go". Deletions only; nothing is rewritten.
- Check: the build after each deletion, the full suite once at the end.

**CLS-18 Settings as a sheet; Map tab on `NavigationLink`**
- Settings opens with `.sheet(isPresented:)`, wrapped in its own `NavigationStack` so a toolbar shows, the way Week 11 teaches.
- Goes away: `model.showingSettings`, the `SettingsView` branch in `RootView.swift` with its `.transition` and `.zIndex`, one `.animation` line, and the `BackLinkView` at the top of `SettingsView`.
- Inside the Map tab, moving to a treatise or a concept uses `NavigationStack` and `NavigationLink { } label: { }` where the code does not need to move the reader itself. If a screen must be opened from code, it stays as it is and the reason is logged.
- Looks different: Settings slides up as a card and can be swiped down.
- Risk: `SettingsView` already presents two sheets of its own (pace and profile). A sheet on a sheet works, but check that swiping the outer one down does not lose a half-typed profile. Sign Out and Delete Account set `showingSettings = false` today; with a sheet they call `dismiss()`.
- Check: `AppShellTests`, `ProfileTests`, `AccessibilityAuditTests`, then the full suite.

**CLS-21 The Book uses Apple's navigation bar and `.searchable`**
- Remove `.toolbar(.hidden, for: .navigationBar)` (2 places, both in `BookTabView.swift`). Each Book screen gets `.navigationTitle`. The system back button replaces `BackLinkView` in `BookQuestionView` and `BookArticleView`.
- `.searchable(text:prompt:)` replaces `BookSearchFieldView` (38 lines, deleted), with the filtered results as a computed property in the view, the Week 14 shape.
- `NavigationStack(path:)` stays. Next and Previous still move the reader from code, and that is an approved exception.
- `BackLinkView` is used in 5 files. CLS-18 removes 1 and this ticket removes 2. `ConceptView` and `TreatiseView` keep theirs unless CLS-18 moves them onto `NavigationLink`. The file is deleted only when no use is left.
- Looks different: a system title bar and search field at the top of the Book.
- Risk: the title font becomes Apple's, not Gloock. Do not restyle the bar with untaught appearance code.
- Check: `BookTests` (the six citations that must be read and the four that must not), `AccessibilityAuditTests`, then the full suite.

**CLS-31 Hard one-line chains become `for` loops**
- Step 1, no changes: list every line in `Summa/` that chains three or more of `.filter`, `.map`, `.sorted`, `.reduce`, `.compactMap`, `.first { }`.
- Step 2: rewrite the number from decision 3 as `for` loops, hardest first. Keep `.sorted` where order matters. There is no taught way to sort.
- Check: the unit tests after each file.

**CLS-33 Close**
- Full suite once more. Remove from `docs/agents-exceptions.md` what was swapped. Log each choice in `docs/decisions-log.md`. Re-score the table in section 1 with the same searches used on 2026-12-07.

Order: CLS-30 first (deletions only, lowest risk), then CLS-18, CLS-21, CLS-31, CLS-33.

## 4. What this PRD leaves alone, and why

- **The 129 fixed font sizes.** `Font.custom(_:size:)` already grows with the reader's text size, and the large-text screenshots prove it. It stays an approved exception.
- **The shared `AppModel` and `@Bindable`.** Splitting it into one ViewModel per screen would be a rewrite of the app.
- **No `@FirestoreQuery`.** Each reader's data is private and is read once by `AppModel`, not by a view.
- **`Canvas`, `Path` and the skill tree drawing.** Nothing from class draws from data.
- **New features.** None.
- **A hand test on an iPhone.** Not in this PRD. The app has not been hand-tested since the tabs and glass buttons landed, and each ticket here changes what a reader sees.

## 5. Risks

- **The score is Fable's, not the professor's.**
- **CLS-18 and CLS-21 change how two screens look.** Peter looks at screenshots before each merge.
- **Each code ticket can break UI tests** that find controls by name.
- **`SessionFlowTests.testReaderIsHandedToTheNextArticleWhenTimeIsLeft` failed once on 2026-12-07** with "Timed out while synthesizing event" and passed twice after. No cause was found. If it fails again during this work, it gets its own look before anything else.
