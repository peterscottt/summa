# Decisions log

Choices Claude made while building unattended, starting 2026-11-24. Each one is the simplest option that fits the 15 decisions and the concept doc. Every one can be reversed; tell Claude which.

## Asked and answered by Peter (2026-11-24)

- Term cards keep the drawn layout (plain meaning, example, line from the article). Sourced definitions come later.
- The next-step button stays locked until the reader scrolls to the end.
- Term cards advance by button and by swipe.
- The plain-words recap is out of v1.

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

## Known rough edges

- On the minutes screen, the keyboard can still crowd the intention field on small phones.
- Long quiz feedback scrolls, with nothing showing that there is more below.
- Text sizes follow the designs and scale with Dynamic Type, but large sizes have not been checked.
