# Decisions log

Choices Claude made while building unattended, starting 2026-11-24. Each one is the simplest option that fits the 15 decisions and the concept doc. Every one can be reversed; tell Claude which.

## Asked and answered by Peter (2026-11-24)

- Term cards keep the drawn layout (plain meaning, example, line from the article). Sourced definitions come later.
- The next-step button stays locked until the reader scrolls to the end.
- Term cards advance by button and by swipe.
- The plain-words recap is out of v1.

After trying the app (2026-11-24):

- "I answer that" gets a thin green rule like the section labels.
- No minutes ticker at the top right of lesson screens. This replaces the build plan's "top bar shows minutes left". The hand-off screen still says how many minutes are left.
- No "Keep reading" button.
- On reading pages the next button does not appear until the reader reaches the end. This replaces the locked outline button in the designs.
- A right quiz answer shows no "Your answer · Right" label.

## Project setup

| # | Decision | Why |
| --- | --- | --- |
| 1 | No iOS 18 simulator testing yet. Xcode 27 reported iOS 18.6 and 18.5 as "not available for download". Everything was tested on iOS 27 only. | Needs an older runtime installed by hand, or an older Xcode. The deployment target is still iOS 18.0. |
| 2 | Fonts are the variable Source Serif 4 files and Gloock Regular from the Google Fonts repository, with their OFL licence files bundled beside them. | Smallest set that gives regular, semibold and italic. |
| 3 | The app is locked to light appearance. | The designs have one look. |

## Content

| # | Decision | Why |
| --- | --- | --- |
| 4 | Quiz options are listed right-answer-first in the lesson file and shuffled at build time with a seed fixed by the question id. | Easy to write and review, stable between builds, not predictable in the app. |
| 5 | A key term is tappable only at its first appearance in each passage. | The first draft made "end" tappable everywhere it appeared. |
| 6 | Underscores in the source text (`_agens_`) are shown as italics. Square-bracket corrections are left as printed. | Matches the printed translation. |
| 7 | Passage labels in the source ("Objection 1:", "I answer that,") are stripped and drawn by the app in the design's style. | So they can be green lead-ins and section labels. |

## Daily session

| # | Decision | Why |
| --- | --- | --- |
| 8 | Today has no tab bar yet. | The three tabs are not built. It will get its own row of three buttons when they are (build plan design flag). |
| 9 | "On pace to finish" is hidden everywhere. | Open question 6. |
| 10 | The prayer checkbox is hidden. | Deferred in the build plan. |
| 11 | Closing a lesson with the X pauses the session clock. Today then shows "Continue". | "The clock counts time spent inside the session." |
| 12 | A session that is in progress when 3 AM passes keeps belonging to the day it started. A new day only starts once that session is done or was never begun. | An article is never cut off, so a session should not be either. |
| 13 | After today's session is done, Today names the next article and says "Come back tomorrow." There is no "Read ahead" button. | One session per day keeps the streak, the clock and the lock simple. The drawn "Read ahead" needs a rule for extra sessions. |
| 14 | Between articles there is a plain hand-off screen: articles read so far, the next article, minutes left, "Next article". | Needed by decision 2 (several articles per session). No design exists. |
| 15 | The answer step opens with a raised green first letter on the first line, not a boxed drop cap. | SwiftUI text cannot wrap lines around a drop cap (build plan design flag). |
| 16 | Citations stay inline. "On the contrary" has no separate source caption. | Build plan design flag. |
| 17 | Quiz: tap a choice, then "Check". Feedback shows "Right" or "Not quite", the three choices marked, the source line with the passage it came from, and the why sentence. A right answer is labelled "Your answer · Right". | Decision 10 (feedback on right answers too). |
| 18 | Unlock is earned the moment minutes are filled with one article finished, even if a second article is still in progress. The session itself ends when that article is finished. | Literal reading of decision 3 plus "an article is never cut off". |
| 19 | When the section runs out before the minutes are filled, the session ends as done and the day counts for the streak. Whether the lock opens in that case is left for open question 1. | The reader did everything available. |
| 20 | The done screen's "Your apps are unlocked" line is hidden. | The lock is not built. |
| 21 | Articles with no separate replies (I-II.1.8) skip the Replies step and show two step diamonds. | That is how Aquinas wrote it. |
| 22 | The streak number on the done screen and on Today is finished days only. Frozen days keep the streak alive but do not add to it. A frozen day in the week row is an outline diamond with a small solid centre. | The freeze "covers" a missed day. No design exists for the frozen mark. |
| 23 | Freezes are worked out from finished days, not stored. A week is Monday to Sunday. | Less to sync and nothing to get out of step. Replaces the "Freeze use" record in the build plan. |
| 24 | Sessions cap at 60 minutes, and planning adds 2 minutes per article for cards and quiz. | Concept doc (pace is 5 to 60; finish-date math adds 2 minutes). |

## Review, tabs and Book

| # | Decision | Why |
| --- | --- | --- |
| 25 | Missed questions are asked right after Begin, before the first term card, under the label "From last time". The session clock runs during them. | Decision 9. They never block the reading. |
| 26 | Questions missed at the same moment come back in id order. | Needs some fixed order. |
| 27 | The Book carries the whole Treatise on Happiness (5 questions, 40 articles), not just the two articles with lessons, and not the whole Summa. | Open question 4. The treatise parses cleanly today; the rest needs the full cross-check first. |
| 28 | In the source, I-II Q2's sixth article is numbered "Art. 5". The parser trusts the word "SIXTH". | A typo in the Gutenberg file. |
| 29 | In I-II.4.4 the reply to objection 1 is a bracketed restoration by the Gutenberg volunteer. It is shown as the reply, without the brackets. | Otherwise the article has no reply 1. Check against the printed edition in Milestone 2. |
| 30 | The tab bar is custom-drawn and flat, as designed, not Apple's glass tab bar. Lessons, quizzes and the Book article page have no tab bar. | Build plan design flag; the visual direction asks for the filled-block style. |
| 31 | The Map tab opens on Today's question screen. | Concept doc: Today is the first screen each day, with the Map one tap back. |
| 32 | Search needs at least 2 characters, matches titles and text, shows up to 50 results, and reads citations such as "I-II q.1 a.2" or "i-ii 1 2". | Simple and predictable. |
| 33 | Text size has five steps (16 to 24 points). "Aa" on the Book article page steps through them, and the same size is used in lessons. | One setting for all reading text. |
| 34 | While a lesson covers the screen, what is underneath is hidden from VoiceOver. | Found by a UI test: covered controls were still reachable. |

## Signup, settings, Map and Mastery

| # | Decision | Why |
| --- | --- | --- |
| 35 | Signup is two screens: welcome, then pace. There is no path choice and no app lock step. | Tour and path are deferred. The lock step would be a screen that does nothing until the lock is built. |
| 36 | The welcome button says "Begin" in the app's own button style. | No sign-in in v1. |
| 37 | The pace screen shows "Time to finish" for the treatise as "About N days": words left at 200 a minute plus 2 minutes an article, divided by the pace. | Open question 6. With one section a calendar date years away makes no sense, but the pace bar needs something to react to. |
| 38 | The pace chosen at signup does not pre-fill the daily minutes. It only drives the time-to-finish estimate. | Concept doc: minutes start blank every day. |
| 39 | Notification permission is asked when the reader turns the daily reminder on in Settings, not during signup. | Nothing needs it before then. Revisit when the shield's "Read now" notification is built. |
| 40 | Settings has Reading (text size, minutes a day), Reminder (switch and time), App lock ("Not available yet"), and About. No Account, Plan or Path rows. | Build plan design flags. |
| 41 | Settings opens from the person icon on the Map wall, as drawn. | Design. |
| 42 | The Map shows the whole cathedral with 33 windows as drawn (7, 9, 9, 8). Only the Treatise on Happiness window is live: green while being read, gold when finished. Its place is the first window of Part I-II. | Open question 5. |
| 43 | The Map's progress line reads "N% of this treatise read". | One section in v1. |
| 44 | On the treatise screen, today's question opens the question screen. Any other question opens in the Book. | Lessons are served in order; reading ahead happens in the Book and does not count. |
| 45 | Today has a small "Map" link at the top left that goes back to the treatise. | "The Map is one tap back." Not drawn. |
| 46 | Mastery levels are provisional: Met after 1 finished lesson that has the concept as a key term, Learning after 2, Mastered after 5. Quiz results and reviews over time are not counted yet. | Open question 8. |
| 47 | Every key term is a concept on the tree. The tree is laid out automatically as a fan from the links between concepts; positions are not hand-set. Links are drawn as straight lines. | Removes the hand-placement work the build plan flagged. |
| 48 | The six draft concepts sit in one branch, "Action". Their links were sketched by Claude and need redrawing by someone who knows Aquinas. | Concept doc: sample links are made up. |
| 49 | The concept page leads with the plain definition, then a line from the Summa that uses the term. A concept's uses open in the Book. | Term cards keep the drawn layout for now (Peter, 2026-11-24). |
| 50 | The machine checks for quiz questions (pipeline step 4) live in scripts/quiz_rules.py and run in the content build and in scripts/check_questions.py. "Rare word" means 6 letters or more; option lengths may differ by up to 1.5 times. | Build plan section 5. The two numbers are starting values. |
| 51 | In the Book, an article page ends with previous and next links, and a sideways swipe does the same. The last article of a question leads to the next question's page. The question page swipes the same way. | Peter asked for tap or swipe to the next one (2026-11-25). |
| 52 | Lessons for I-II.1 Articles 3 to 8 are drafted by Claude as placeholders, like Articles 1 and 2: nine new terms and a new "Last End" branch in the Mastery tree (Article 3 adds one term to the "Action" branch). None of it is checked by Peter or an Aquinas reader. | SUM-25. Article 8 has no replies in the text, so its "argues" question uses the answer. |
| 53 | Lessons for I-II.2 Articles 1 to 8 are drafted by Claude as unchecked placeholders: 16 new terms, a new "False Happiness" branch in the Mastery tree for the goods Aquinas rules out (wealth, honor, glory, power, bodily goods, pleasure), and more "Last End" terms for Articles 7 and 8. The lesson file uses only its own terms, though a concept may name an I-II.1 concept as its parent. The build now reads every file in Content/lessons. The hand-off UI test no longer walks to the end of the section, so it does not grow with each new lesson. | SUM-26. Nothing here is checked by Peter or an Aquinas reader. |
| 54 | Lessons for I-II.3 Articles 1 to 8 are drafted by Claude as unchecked placeholders: 17 new terms in a new "What Happiness Is" branch of the Mastery tree, with parents that may name I-II.1 and I-II.2 concepts. Where Aquinas answers with a distinction (for example, uncreated as to its object but created as to the attaining), the "says" right option keeps the distinction and the wrong options are the one-sided versions. | SUM-27. Nothing here is checked by Peter or an Aquinas reader. Article 8 has no reply to Objection 3 in the text, so its "argues" question uses Objection 2. |
| 55 | The text of I-II Questions 1 to 5 was cross-checked against New Advent (same translation, different edition) by scripts/crosscheck_newadvent.py. The report is docs/review/text-crosscheck.md. Nothing has been corrected yet. | SUM-28. Follows the Q3 A5 source text fault. New Advent is only a second copy, so each difference still needs a person to decide which edition is right. |
| 56 | A corrections file, scripts/corrections.json, is added to the text pipeline. parse_summa.py applies it before it counts words, and each old text must match exactly once. Two corrections are applied: the dropped words in I-II.3.5 and "perfection" to "perception" in I-II.4.5. | SUM-29. "Perception" is Claude's judgment from the New Advent copy and was not checked against the Latin. |
| 57 | Lessons for I-II.4 Articles 1 to 8 are drafted by Claude as unchecked placeholders: 16 new terms (2 per article) in a new "What Happiness Requires" branch of the Mastery tree, with parents drawn from the I-II.1 to I-II.3 concepts, and 24 questions (3 per article). Where the text separates what is essential from what only adds to well-being, the right option keeps that distinction. | SUM-30. Nothing here is checked by Peter or an Aquinas reader. Twelve Latin terms were written from memory and are listed in the lesson file note. |
| 58 | Lessons for I-II.5 Articles 1 to 8 are drafted by Claude as unchecked placeholders: 16 new terms (2 per article) in a new "Reaching Happiness" branch of the Mastery tree, with parents drawn from this file and the I-II.1 to I-II.4 concepts, and 24 questions (3 per article). Every article of the treatise (Questions 1 to 5, 40 articles) now has a lesson. | SUM-31. Nothing here is checked by Peter or an Aquinas reader. Twelve Latin terms were written from memory and are listed in the lesson file note. |
| 59 | A VoiceOver pass covers every main screen: signup, Today, minutes and intention, term card, objections, answer, replies, quiz, quiz feedback, done, Book contents, question and article, Map wall, treatise, Settings, Mastery tree and concept page. It is the automated accessibility audit (`SummaUITests/AccessibilityAuditTests`) run on the iOS 27 simulator, not a person listening with VoiceOver on a phone. The audit fails on missing element descriptions, undetected elements and wrong traits, and only records contrast, Dynamic Type, clipped text and small tap areas. No label changes were needed. The only enforced findings were empty decorative drawings (the tile border strips, the tile pattern behind Today and the thin progress bar on the Map wall), which are already hidden from VoiceOver and are ignored in the test with a comment. | SUM-32. The `.action` and `.parentChild` audits exist only on macOS, so they are not used. A person should still listen to the app with VoiceOver on a real iPhone. |

## Known rough edges

- On the minutes screen, the keyboard can still crowd the intention field on small phones.
- Long quiz feedback scrolls, with nothing showing that there is more below.
- The Mastery tree sits low in its box and leaves a gap under the branch tabs while a branch has only a few concepts.
- Text sizes follow the designs and scale with Dynamic Type. Checked on the iOS 27 simulator at the largest standard size (extra-extra-extra-large) and at accessibility-large: every screen can still be scrolled to all its content and every main button is reachable. Fixes were caps (Dynamic Type limited to the default size) on a few small controls (Map title, Open button, Aa, minutes left, Mastery tree labels and legend) and a scrolling key term card at accessibility sizes. Sizes above accessibility-large were not checked.
- At accessibility sizes the location line and section labels wrap or shrink, step diamonds and the header crowd together, and the minutes slider sits under the pinned Begin button until the page is scrolled.
- At accessibility sizes the quiz question and answers fill most of the screen, so each quiz and feedback screen needs scrolling to see all answers.
- At accessibility sizes the Mastery tree stays small because its labels are capped, so it is hard to read there.
- Accessibility audit, signup: the welcome title and the pace screen (the question, the Time to finish label, the estimate and the Start reading button) are reported as possibly clipped. The audit also reports text on the hidden screens behind signup.
- Accessibility audit, Today and the minutes screen: the question and article titles are reported as possibly clipped, and the Article 1 label and the article title as low contrast on the minutes screen.
- Accessibility audit, term card and reading pages: the question and article titles and the Key terms label are reported as possibly clipped, and the Of Man's Last End title as low contrast on the term card. The step line and the progress marks (Step 1 of 3, Objections read, Term 1 of 3, Terms seen) and the location line are reported as small tap areas.
- Accessibility audit, quiz and feedback: the quiz progress marker and the location line are reported as small tap areas. The Right answer and Your answer labels do not grow with Dynamic Type. The titles are reported as possibly clipped.
- Accessibility audit, done screen: Come back tomorrow, Done today, Next and the article title are reported as possibly clipped.
- Accessibility audit, Book: Part I-II, the question count and the search field text are reported as possibly clipped on the contents page, and the location lines on the question and article pages as small tap areas.
- Accessibility audit, Map wall, treatise and Settings: the Summa Theologiae heading and the Open button do not grow with Dynamic Type, Treatise on Happiness and the Questions label are reported as possibly clipped, and the wall and the treatise location line as small tap areas.
- Accessibility audit, Mastery tree and tab bar: the legend names (Mastered, Learning, Met, Locked) and the tab bar names (Map, Book, Mastery) do not grow with Dynamic Type, and the tab bar is reported as low contrast on several screens.
- Accessibility audit, clipped text checked by eye (2026-11-30): every "possibly clipped" report above was compared with a screenshot at the default text size on the iPhone 17 simulator (iOS 27): the two signup screens, Today before and after a lesson, minutes and intention, term card, reading pages, quiz, feedback, done, Book contents, treatise and Map wall. No text is cut off on any of them, so nothing was changed. Why the audit reports them is not known. Not rechecked here: larger text sizes (last checked by eye in SUM-21) and smaller phones.
- Accessibility audit, low contrast checked by calculation (2026-11-30): contrast ratios were worked out from the colors in `Summa/Theme/Theme.swift` with the WCAG formula. Tab bar: eggshell on green and green on eggshell are both 8.0 to 1, well above the 4.5 to 1 needed for small text, so that report is a false alarm. Minutes screen: the Article 1 label in the location line is green on eggshell (8.0 to 1) and the article title is the text color on eggshell (13.2 to 1), so both pass. The same wording also sits on the Today screen covered behind the lesson, and the audit does not say which copy it means. Term card: Of Man's Last End is not drawn on the card; it is the Today title behind the lesson, so the audit is most likely comparing hidden text with the cover's color. On Today itself it is eggshell on green, 8.0 to 1. The lowest contrast used for any text in the app is the quiet color on eggshell, 5.25 to 1, which passes. The faint color (2.4 to 1) is used only for drawn outlines, never for text. Nothing was changed. Not measured: the pattern behind Today (30% see-through), and real pixels on a phone screen.
- **Source text fault (found 2026-11-26).** The Gutenberg text of I-II Q3 A5 dropped "in contemplation, but secondarily," from the last sentence of the answer, which reversed Aquinas. It was corrected on 2026-11-28 through `scripts/corrections.json`, together with one wording slip in I-II Q4 A5.
- **AGENTS.md conformance, STD-06 (2026-11-30).** The `-summaNow` testing argument is now read with `Date.ISO8601FormatStyle` in local time instead of `DateFormatter`. Both give the same moment for every time the UI tests pass, including the 2:59 and 3:00 AM rollover cases. They differ only for a local time that does not exist (2:30 AM on the night clocks go forward): the old parser gave nothing and the app quietly used the real clock; the new one moves it to 3:30 AM. Accepted, because the argument is for testing only and no test uses such a time.
- **AGENTS.md conformance, STD-11 (2026-11-30).** Checked every label-style `Button` in the app target (32) for a title VoiceOver can read. Each one already has one: a `Text` in its label (most use `ArrowLabel(title:)`, which wraps a `Text`) or an explicit `.accessibilityLabel`. The accessibility audit tests pass on all of them. No code was changed. Buttons with drawn labels keep their custom style (approved exception in `docs/agents-exceptions.md`).
- **AGENTS.md conformance, STD-23 (2026-12-01).** The `Reminder` enum moved to `Summa/App/Reminder.swift`, not `Summa/Screens/Settings/` as the PRD said. It schedules a notification and draws nothing, so it sits with the other non-view types (`AppTab`, `ReadStatus`).
- **AGENTS.md conformance, finished (2026-12-01).** STD-01 to STD-29 of `docs/agents-conformance-prd.md` are on branch `agents-conformance`. The app target went from 20 Swift files to 90, one View per file, with no change to how the app looks or works: every large-text screenshot matches the baseline, apart from a one-pixel anti-aliased edge where two progress bars stopped using GeometryReader and the blinking text cursor. Choices made along the way: STD-11 needed no code; STD-21 and STD-22, STD-23 and STD-24, and STD-27 and STD-28 were each done by one executor (separate files), and STD-27 and STD-28 share one commit because `RootView.swift` carries a rename from each; Book navigation moved into `AppModel+BookNavigation.swift` so the swipe and the next and previous links share it; `MapScreen` became a Swift File because `AppModel` uses it (the PRD had it inside `MapTabView`). The final sweep found 10 `catch` blocks in `AppModel` that stored the error without printing it; they now print too. Not done, not in scope: no view has a `#Preview` (AGENTS.md mentions them on its learned list, not as a code rule).
- **Firestore work, FS-01 (2026-11-30).** The store's function list (`UserStoring`) differs from the old `UserStore` in two ways. The records are now structs, so the single `save()` is replaced by `saveSettings(_:)` and `saveSession(_:)`: read a record, change the copy, hand it back. `profile()` returns nil until a profile has been saved, because a new account has none until the reader types a name. `answerSummaries()` and `isBookmarked(_:)` are written once on the protocol, so each store does not repeat them.
- **Firestore work, FS-02 (2026-11-30).** `LocalUserStore` saves to `LocalUserStore.json` in Application Support. If that file cannot be read (damaged, or saved by an older version of the records), the store prints an error and starts empty instead of stopping the app, because it only ever holds test data. Tests never write to that place; each uses its own temporary file. Beyond the 7 copied tests there are 5 new ones: the profile, reading everything back from the file, in-memory writing no file, erase emptying the file, and the unreadable file.
- **Firestore work, FS-03 (2026-12-02).** `AppModel` now reads the store once in `load()` and keeps the settings, today's session, the answers and the finished days in its own properties. Every action changes those first and saves in a background `Task`. Choices made on the way: (1) when 3 AM passes while the app is open, the new day starts from memory with no saved session and nothing is read again; (2) `-resetStore YES` deletes the stand-in store's file before the store is made, because erasing through the store is now `async` and `AppModel.live()` is not; (3) if a background save fails, the screen keeps showing the change and the error is printed and kept in `lastError`, so memory and the store can differ until the next launch; (4) `SummaApp` shows a spinner on the eggshell background until `load()` finishes. Full UI suite on the iPhone 18 Pro simulator: 22 passed, 0 failed, 1 skipped (LargeTextScreenshots), the same as before the change.
- **Firestore work, FS-04 (2026-12-02).** SwiftData is gone: the old `UserStore`, the five `@Model` classes and the 7 old store tests are deleted. Saved data now lives only in the stand-in store's JSON file until the Firestore store is built in Phase 2. Gate 1: 85 SummaKit tests pass; full UI suite on the iPhone 18 Pro simulator 22 passed, 0 failed, 1 skipped (LargeTextScreenshots). A first run of the suite failed one test with "Timed out while synthesizing event" because the Mac slept three times during it (low battery, then the lid); it passed when run again on AC power.
- **Firestore work, FS-05 (2026-12-02).** firebase-ios-sdk 13.2.0 is added with only `FirebaseAuth` and `FirebaseFirestore`. `FirebaseApp.configure()` runs at launch unless `-localStore YES` is passed; every UI test now passes it. `GoogleService-Info.plist` and `Secrets.swift` are in `.gitignore`. Peter kept the bundle id `com.summaapp.ios`. For testing, Peter approved installing the Firebase emulator tools on this Mac: `firebase-tools` 15.38.0 (npm, in `~/.npm-global`) and Java 21 (`brew install openjdk@21`, not made the system default). Checked: the app builds and launches with Firebase configured and nothing printed as an error; full UI suite 22 passed, 0 failed, 1 skipped.
