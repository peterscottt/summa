# PRD: Take Summa from about 7.5 to 9 against the course standards

Written 2026-12-07, from `main` at `d347507` (after pull request 12). Line counts and file counts are from that commit and will drift.

Standard: `AGENTS.md` (BZAN2165, "Updated: Week 14") and `docs/class-techniques-prd.md`.

Nothing in this PRD has been built or tested. Every ticket is a plan.

## 1. Where the 7.5 came from

There is no grading rubric in `~/Downloads/Swift final project context`. None of the 12 slide decks has a page on the final project or on grading. So the score is Fable's own reading of `AGENTS.md`, not the professor's. Ticket CLS-28 exists to fix that first.

| Area | Now | Target | What holds it back |
|---|---|---|---|
| Banned APIs and code rules | 9.5 | 9.5 | Nothing. Every check prints zero. |
| Class-techniques PRD | 8.5 | 9.5 | CLS-18 and CLS-21 are not built. |
| Course shapes | 6 | 7.5 | Hand-built Settings screen, back link and search box. One `.navigationTitle` in the whole app. 129 fixed font sizes. |
| "I can explain every line" | 6 | 8.5 | 98 Swift files, 6,629 lines, and 55 untaught techniques plus 12 rule exceptions in `docs/agents-exceptions.md`. |
| Tests and docs | 9 | 9.5 | No hand test on an iPhone since the tabs and glass buttons landed. |

The largest gain is the fourth row, and it needs no code.

## 2. Decisions Peter must make before any ticket starts

| # | Question | Fable's suggestion |
|---|---|---|
| 1 | Is there a rubric or handout for the final project? | Send it. If it names things this PRD does not cover, the PRD changes. |
| 2 | Do CLS-21 (the Book gets Apple's navigation bar and `.searchable`)? It changes the look of the Book tab the most. | Yes. It removes two hand-built views and three untaught techniques, and it is the screen a grader is most likely to compare with class. |
| 3 | Do CLS-18 (Settings as a `.sheet`, Map tab on `NavigationLink { } label: { }`)? | Yes. Peter already said yes on 2026-12-04; it was never built. |
| 4 | Fonts: keep `Theme.display(22)` and `Theme.serif(17)` with numbers? | Keep. See section 5. |
| 5 | Which files will Peter show and explain? | Pick about 10 in CLS-29. |
| 6 | When is the project due? | Unknown to Fable. The order in section 4 puts the no-risk tickets first. |

## 3. Tickets

Rules for every ticket (the same as `docs/class-techniques-prd.md`):
- One commit, message starts with the ticket ID.
- Plan first and wait for "go" on any ticket that changes Swift code, as `AGENTS.md` says.
- After adding, moving or deleting a file: `xcodegen generate`, and commit the regenerated `Summa.xcodeproj`.
- Tests run from `~/summa-tests`, simulator picked by id, one `xcodebuild` at a time, Mac kept awake. A ticket that changes a control changes the UI tests that tap it, committed in `~/summa-tests`.
- If a ticket cannot be done as written, stop and log it in `docs/decisions-log.md`.

### Phase 0: No code

**CLS-27 Bring the exceptions file up to date** (done with this PRD)
- `docs/agents-exceptions.md` gains `.buttonSizing`, `.controlSize`, the `List` row modifiers, `.scrollContentBackground`, `@ScaledMetric`, `.scrollDisabled` and `.defaultMinListRowHeight`. The line about drawn tab bar icons is corrected.

**CLS-28 Get the real standard**
- Peter finds the final project handout, rubric or showcase instructions (Canvas, email, or the Week 2, 8 or 12 material that is not in the folder) and adds it to `~/Downloads/Swift final project context`.
- Fable re-scores against it and edits this PRD.
- Done when: the table in section 1 is replaced by one that follows the rubric, or Peter confirms there is none.

**CLS-29 A walkthrough Peter can speak from**
- New `docs/walkthrough.md`. Peter picks about 10 files to show. Fable suggests: `SummaApp.swift`, `ContentView.swift`, `RootView.swift`, `TodayContentView.swift`, `SetupView.swift`, `QuizView.swift`, `BookmarksView.swift`, `SettingsView.swift`, `FirestoreUserStore.swift`, and one model file such as `SessionEngine.swift`.
- For each file: what it is for (two sentences), which class week each main technique comes from, and every untaught technique in it with its line from the exceptions file.
- One page at the end: "the 10 questions most likely to be asked", taken from Part 1 of the audit, each with a three-sentence answer.
- Docs only. Fable drafts; Peter rewrites each answer in his own words, because the point is that he can say it.
- Done when: Peter has explained each of the 10 files out loud once without the page.

### Phase 1: Class techniques that are still missing

**CLS-18 Settings as a sheet; Map tab on `NavigationLink`**
- Settings opens with `.sheet(isPresented:)`, wrapped in its own `NavigationStack` so a toolbar shows, the way Week 11 teaches. `model.showingSettings` and its `.transition` in `RootView.swift` go.
- Inside the Map tab, moving to a treatise or concept uses `NavigationStack` and `NavigationLink { } label: { }` where the code does not need to move the reader itself.
- Looks different: Settings slides up as a card and can be swiped down.
- Risk: `SettingsView` already presents two sheets of its own (pace and profile). A sheet on a sheet works, but check that swiping the outer one down does not lose a half-typed profile.
- Check: `AppShellTests`, `ProfileTests`, `AccessibilityAuditTests`, then the full suite.

**CLS-21 The Book uses Apple's navigation bar and `.searchable`**
- Remove `.toolbar(.hidden, for: .navigationBar)` (2 places). Each Book screen gets `.navigationTitle`. The system back button replaces `BackLinkView` in the Book.
- `.searchable(text:prompt:)` replaces `BookSearchFieldView` (38 lines), with the filtered results as a computed property in the view, the Week 14 shape.
- `NavigationStack(path:)` stays. Next and Previous still move the reader from code, and that is an approved exception.
- `BackLinkView` is used in 5 files: 2 in the Book (`BookQuestionView`, `BookArticleView`) and 3 outside it (`SettingsView`, `ConceptView`, `TreatiseView`). The 2 Book uses go here. CLS-18 may remove more. The file is deleted only when no use is left.
- Looks different: a system title bar and search field at the top of the Book. Peter looks at screenshots before the merge.
- Risk: the title font becomes Apple's, not Gloock. If that is not acceptable, stop and log it; do not restyle the bar with untaught appearance code.
- Check: `BookTests` (the six citations that must be read and the four that must not), `AccessibilityAuditTests`, then the full suite.

**Gate 1:** full suite from `~/summa-tests` (unit and UI). The large-text screenshots will differ on purpose. Look at every one. Update `docs/agents-exceptions.md`: remove what was swapped.

### Phase 2: Less to explain

**CLS-30 Find code nothing uses**
- Audit only, then a plan: every view, function and `Theme` value in `Summa/` that nothing else refers to. (`Theme.greenEdge` and `Theme.eggshellEdge` belonged to the old 3D button, deleted in CLS-22. A search on 2026-12-07 found no use of either, so they are the first two.)
- Fable has not run the rest of this audit. The number of lines it would remove is unknown.
- Each deletion is its own small commit after Peter says "go".
- Check: the build, then the full suite once at the end.

**CLS-31 One more pass on the hardest one-line chains**
- CLS-16 rewrote four. List the remaining lines that chain three or more of `.filter`, `.map`, `.sorted`, `.reduce`, `.compactMap`. Rewrite as `for` loops only those in the 10 files from CLS-29.
- Keep `.sorted` where order matters. There is no taught way to sort.
- Check: the unit tests after each file.

### Phase 3: Prove it on a phone

**CLS-32 Hand test on Peter's iPhone**
- A checklist in `docs/hand-test.md`: sign up, sign out, sign in; one full session start to finish; Keep reading; leave mid-article and reopen; bookmark, then swipe to delete; search the Book by citation and by word; Settings (text size, pace, reminder on and off, profile); Delete Account; airplane mode for one session; largest text size on Today, a quiz and the Book.
- Peter runs it. Fable cannot.
- The Screen Time lock is not on the list. It is blocked on Apple enrollment (`docs/apple-setup-checklist.md`).
- Done when: every line is ticked or has a note, and each note is either fixed or logged.

**CLS-33 Close**
- Full gate once more. Update `docs/agents-exceptions.md` and `docs/decisions-log.md`. Re-score section 1 with the same searches used on 2026-12-07.

## 4. Order, if time is short

1. CLS-28 and CLS-29. No code, no risk, largest gain.
2. CLS-32. Finds real bugs before a grader does.
3. CLS-18. Small, already approved.
4. CLS-21. Largest visible change; do it only with a free day after it for screenshots and fixes.
5. CLS-30, CLS-31. Stop whenever time runs out.

## 5. What this PRD leaves alone, and why

- **The 129 fixed font sizes.** `Font.custom(_:size:)` already grows with the reader's text size, and the large-text screenshots prove it. Swapping to `.title` and `.body` would throw away the app's typefaces for a rule the app already meets in spirit. It stays an approved exception.
- **The shared `AppModel` and `@Bindable`.** The session, the clock and the saved data are shared by every tab. Splitting it into one ViewModel per screen would be a rewrite of the app, with more risk than gain.
- **No `@FirestoreQuery`.** Each reader's data is private and is read once by `AppModel`, not by a view.
- **`Canvas`, `Path` and the skill tree drawing.** Nothing from class draws from data.
- **New features.** None. A 9 comes from fewer surprises, not more code.

## 6. Risks

- **The score is Fable's, not the professor's.** A rubric could move it either way. CLS-28 comes first for that reason.
- **CLS-21 changes the look Peter showed at the showcase.** Decision 2 is his.
- **Each code ticket can break UI tests** that find controls by name. Every code ticket updates its tests in the same round.
- **`SessionFlowTests.testReaderIsHandedToTheNextArticleWhenTimeIsLeft` failed once on 2026-12-07** with "Timed out while synthesizing event" and passed twice after. No cause was found. If it fails again during this work, it gets its own look before anything else.
- **The 9 is an estimate.** If every ticket lands as written, Fable's own scoring would come out between 8.5 and 9. CLS-33 measures it.
