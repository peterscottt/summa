# Summa App: v1 build plan

Last updated: 2026-11-24 (version 2, after the 15 decisions)

**Inputs.** This plan is built from the "Final screens" page of the design canvas (23 screens), the product decisions saved so far, and the 15 answers given on 2026-11-24. The two project docs (`summa-app-concept.md` and `summa-app-visual-direction.md`) could not be opened from the session that wrote this plan. Check this plan against the concept doc before building. Where they disagree on anything not listed under "Decisions in this version", the concept doc wins.

**The short version.** v1 is an offline-first iPhone app with no server and no sign-in. It ships one section of the Summa as lessons: the Treatise on Happiness. The reader sets minutes each day and reads as many articles as it takes to fill them. Each article ends with a three-question quiz built by a checked pipeline. The biggest risks are Apple's Screen Time approval, the unreliable daily re-lock, and how fast readers will run out of v1 content.

### Decisions in this version

| # | Decision |
| --- | --- |
| 1 | First section is the Treatise on Happiness (Part I-II, Questions 1 to 5). The rest of the Summa comes later. |
| 2 | Each day the reader reads as many articles as it takes to fill their minutes. An article is always finished once started. |
| 3 | Apps unlock when the full minutes are done, with at least one article finished. |
| 4 | Minutes turn into articles at 200 words a minute to start. The app then learns each reader's real pace. |
| 5 | A quiz follows every article. |
| 6 | Three choices per question, not four. |
| 7 | Each quiz has one question of each type: what the text says, what it means, how the argument works. |
| 8 | A wrong answer does not stop the article from counting. |
| 9 | Missed questions come back at the start of the next session. |
| 10 | After every answer, right or wrong, show the source line and one sentence of why. |
| 11 | Two checkers approve every question: Peter, plus one reader trained in Aquinas. |
| 12 | The app sends anonymous right and wrong counts so weak questions can be found. |
| 13 | One streak freeze per week. |
| 14 | No Sign in with Apple in v1. |
| 15 | "Read now" on the shield sends a notification that opens today's lesson. |

---

## 1. What v1 includes and leaves out

### In

| Area | What ships |
| --- | --- |
| Signup | Welcome, set pace, choose apps to lock (can skip with "Not now"). No sign-in. |
| Daily session | Today's screen, minutes and intention, then for each article: key term cards, objections, answer, replies, three-question quiz with feedback. Repeats until the minutes are filled. Then done and streak. |
| Lessons | Treatise on Happiness: 5 questions, 40 articles (count to be confirmed by the pipeline) |
| Quiz system | The full pipeline in section 5, plus review of missed questions |
| Map tab | Cathedral wall and treatise screen (see open question 5 on how this looks with one section) |
| Book tab | Contents, articles in a question, one article as a long page, search, bookmarks, text size |
| Mastery tab | Skill tree and concept pages, covering only concepts in shipped lessons |
| App lock | Chosen apps locked until today's minutes are done, custom shield, re-lock next day |
| Streak | Daily streak with one freeze per week |
| Settings | Text size, daily reminder, locked apps |

### Out (deferred)

- Every section except Happiness, as lessons.
- Sign in with Apple and any account.
- The 30-day tour and the path choice screen (assumed, see open question 3).
- Paywall and subscriptions. Hide the "Plan" row in Settings.
- The guess-before-reading step.
- The prayer screen. Hide its checkbox on the intention screen.
- Groups (parish, class, club).
- iPad, Android, web, widgets, Apple Watch.
- Any AI features inside the app. AI only drafts content before people check it.

### One warning about scope

The Treatise on Happiness is short. At a rough 700 words an article, 40 articles is about 28,000 words. At 200 words a minute plus quiz time, that is about three hours in total. **A reader at 15 minutes a day finishes v1 in about two weeks.** The plan needs an answer for what happens next (open question 1), and the second section should be in the pipeline before launch.

---

## 2. Build order

Sizes are rough: S is days, M is a week or two, L is several weeks.

| # | Milestone | Size | Done when |
| --- | --- | --- | --- |
| 0 | Setup and proofs | S | Apple entitlement request sent. A test app on a real phone can lock an app, unlock it, re-lock it the next morning, and open a lesson from the shield's notification. One question (I-II, Q1) runs through the text pipeline. |
| 1 | Daily session, hand-made data | M | A full session works with two hand-made articles (I-II, Q1, A1 and A2): minutes, terms, reading, quiz with feedback, hand-off to the next article, stop when minutes are filled, done screen. Progress survives closing the app. |
| 2 | Text pipeline | M | Clean, checked text for the Happiness section is in the app (and the full text, if the Book carries it). |
| 3 | Quiz system | L | The pipeline in section 5 runs end to end. All 40 articles have terms and three approved questions. |
| 4 | Signup and settings | S | Pace, reminder, text size, locked-apps row. |
| 5 | App lock | M | Picker in signup and settings. Shield shows the next article. Finishing the session unlocks. Apps re-lock the next day. Notification opens the lesson. |
| 6 | Streak, freeze, missed-question review | S | Weekly freeze works. Missed questions return at the next session. |
| 7 | Book tab | M | Contents, question, article, search, bookmarks. |
| 8 | Map and Mastery tabs | M | Both draw from real progress. |
| 9 | Sync, counts, polish, ship | M | iCloud backup survives a reinstall. Anonymous quiz counts arrive. VoiceOver and large text pass. TestFlight, then App Store review. |

Why this order:

- The daily session is the product, so it comes first and gets the most testing.
- The lock is proven in Milestone 0 but built in Milestone 5. If Apple's approval is slow or the re-lock is unreliable, you know in week one.
- The quiz system is the longest job and does not need the app. It can run alongside Milestones 4 to 8.
- The three tabs only read data the session already saves. They can slip without breaking the core.

### Built-in tools to use

| Need | Use |
| --- | --- |
| Screens and navigation | SwiftUI `NavigationStack`, `TabView` |
| Saving progress | SwiftData |
| Backup and sync | CloudKit private database (through SwiftData) |
| Anonymous quiz counts | CloudKit public database |
| Tappable terms in text | `Text` with `AttributedString` links |
| Minutes and pace sliders | `Slider` |
| Search | `.searchable` |
| Reminder and shield notification | UserNotifications (local, no server) |
| App lock | FamilyControls, ManagedSettings, DeviceActivity |
| Rose window, cathedral wall, skill tree | SwiftUI `Canvas` or `Shape` |
| 3D main button | One custom `ButtonStyle`, reused everywhere |
| Fonts | Gloock and Source Serif 4, bundled (both are open-license Google Fonts) |

---

## 3. How a daily session works

1. The reader sets minutes and an intention. Both are fresh each day.
2. If any questions were missed last time, they are asked first (up to three). They do not block anything.
3. The app serves the next unread article: term cards, objections, answer, replies, quiz.
4. After the quiz, the app checks the clock.
   - Time left: go to the next article.
   - Time used up: the session is done.
5. An article is never cut off. If time runs out mid-article, the reader finishes it and its quiz.
6. Done screen, streak, apps unlock.

Rules:

- **Unlock rule:** minutes filled and at least one article finished.
- **The clock** counts time spent inside the session, including term cards and quizzes. It pauses when the app is in the background. (Assumed, see open question 9.)
- **The top bar** shows minutes left in today's session.
- **Planning:** to guess how many articles fit, the app uses 200 words a minute at first. After a few sessions it uses the reader's own measured pace.
- **Finish date:** words left in the section, divided by pace and daily minutes.
- **Streak:** a day counts when its session is done. One missed day per week is covered by a freeze.

---

## 4. Data model

Two stores. **Content** is read-only and ships inside the app. **User data** is small, saved with SwiftData, and backed up to iCloud.

### Content (read-only)

| Record | Key fields | Notes |
| --- | --- | --- |
| Part | id (`I`, `I-II`, `II-II`, `III`), title, order | Four records |
| Treatise | id, part, title, first and last question, window row and slot, has lessons | About 40. Only Happiness has lessons in v1. |
| Question | id (`I-II.1`), part, treatise, number, title, article count | |
| Article | id (`I-II.1.1`), question, number, title, word count, has lesson | Word count drives time estimates |
| Passage | id, article, kind (objection, on the contrary, answer, reply), number, order, paragraphs | The unit all quotes point to. Paragraphs drive "Keep reading". |
| Term | id, Latin, English, plain definition, example, source quote, concept (optional) | The card shown before reading |
| Term occurrence | term, passage, start, end | Makes a word tappable in the text |
| Article key terms | article, ordered list of terms | The term cards |
| Concept | id, name, Latin, branch, parent concepts, tree ring and angle, source quote | A node on the skill tree |
| Concept use | concept, article | Feeds the concept page and mastery level |
| Source quote | id, author, work, location, translator, edition year, text, checked by, checked on | For Aristotle and other outside sources |
| Quiz question | id, article, type (says, means, argues), prompt, three options, right option, evidence (passage, start, end), why sentence, status, checker 1, checker 2, version | Three per article, one of each type |
| Reading order | section, order, article | The order lessons are served |

Rule: a quote from the Summa is never stored as copied text. It is stored as a pointer (passage, start, end) and drawn from the real text. A quote cannot drift from the source.

### User data (saved, backed up)

| Record | Key fields | Notes |
| --- | --- | --- |
| Settings | default minutes, start date, text size, reminder on, reminder time, lock on, measured reading pace | One record |
| Session | local day, minutes set, intention, started at, active seconds, done (yes or no) | One per day |
| Lesson completion | article, session, finished at, seconds spent | One per finished article. The source of truth for progress. |
| Quiz answer | question, question version, chosen option, right or wrong, answered at, is a review (yes or no) | Feeds the missed-question queue |
| Freeze use | week, day covered | At most one per week |
| Bookmark | question or article, created at | Book tab |

### Worked out, not stored

- **Streak:** counted from done sessions and freeze uses.
- **Missed-question queue:** questions whose latest answer is wrong.
- **Map progress:** finished articles divided by all articles.
- **Mastery level:** counted from finished articles that use a concept (rule still open, see question 8).
- **Finish date:** words left, pace, and daily minutes.

Only lessons count toward these. Reading in the Book does not.

### Stays on the phone only

- The locked-app choice. Apple gives the app hidden tokens, not app names, and the tokens only work on that phone.
- A tiny shared note for the lock extensions: the next article's title, its minutes, and whether today is done.

### Sent anonymously

- Per question and version: how many times each of the three options was picked. No user ID, no intention text, nothing else.

---

## 5. The quiz system

### What a quiz is for

- To make the reader pull the article back out of memory, which builds memory better than rereading.
- To check understanding, never to trick.
- To send the reader back to Aquinas's own words every time.

### The shape of every quiz

Three questions per article, three choices each.

| Type | What it asks | Example shape |
| --- | --- | --- |
| Says | What the text states, in new words | "What does Aquinas conclude about X?" |
| Means | What a term or claim means in plain words | "When Aquinas calls X the 'last end', he means..." |
| Argues | How the argument works | "Which objection does this reply answer?" or "Why does Objection 2 fail, according to the reply?" |

After every answer, right or wrong, the reader sees:

- Right or wrong, and which choice was right.
- The exact line from the article, drawn from the text by pointer.
- One sentence of why.

### The rulebook

Every question must pass all of these. They follow the standard research guidelines for multiple-choice writing.

- One choice is clearly right. The other two are clearly wrong according to the text.
- The question is reworded. It does not copy the article's sentence.
- It asks about a main point, not a small detail.
- The prompt is a full question that makes sense with the choices covered.
- No "all of the above" or "none of the above".
- No "not" or "except" questions.
- No trick wording and no opinions. Never ask whether Aquinas is right.
- The three choices match in length, grammar, and style.
- The right choice does not repeat a rare word from the prompt.
- Wrong choices are tempting to someone who skimmed.
- Questions in the same quiz do not give away each other's answers.
- Plain words. Any technical term used is one the lesson taught.

### Where good wrong answers come from

- **The objections.** Aquinas hands you tempting wrong views in every article. This is the best source.
- A nearby idea from another article in the same question.
- A common first-time misreading of a term.

### The pipeline

| Step | Who | What happens |
| --- | --- | --- |
| 1. Example set | People | Before any AI drafting, Peter and the Aquinas reader hand-write about 10 model questions with feedback. These become the examples the AI imitates. |
| 2. Article brief | AI, then a quick human skim | A short map of the article: the conclusion, the point of each objection, which reply answers which objection, the key terms. |
| 3. Draft | AI | Three candidates for each of the three types (nine per article). Each has three choices, an evidence quote, a why sentence, and a note on why each wrong choice is wrong. |
| 4. Machine checks | Script | The evidence quote must match the article text exactly, or the question is dropped. Three choices only. Banned phrases. Choice lengths within a set range. |
| 5. AI checks | A separate AI pass that did not write the question | Covered-text test: can it be answered from the choices alone? If yes, the wording leaks the answer. Open-book test: with the article, is only one choice defensible? Rulebook test: any rule broken? |
| 6. Pick | AI proposes, people decide | The best candidate of each type goes to review. The others are kept as spares. |
| 7. Check 1 | Peter | Clear, fair, sounds right, not "AI-sounding". |
| 8. Check 2 | Aquinas reader | The meaning is right. The wrong choices are truly wrong. The why sentence is accurate. |
| 9. Approve | Both | Status moves to approved. Only approved questions ship. |

Three guards against trusting the AI too much:

- **Answer before you look.** Each checker answers the question blind, then sees the marked answer. If they disagree with it, the question is flagged.
- **Rejections are logged with a reason.** The reasons feed back into the drafting instructions.
- **The checker AI is never the writer AI's last word.** AI checks catch format problems well. They are weak on whether the content is right. People decide that.

### Statuses

Draft, machine-passed, reviewed once, approved, retired. Each change records who and when. Editing an approved question makes a new version.

### After launch

Using the anonymous counts, flag a question when:

- Fewer than half of readers get it right.
- Nearly everyone gets it right (above about 95 percent).
- A wrong choice is picked more often than the right one.
- A wrong choice is almost never picked.

Starting target: 70 to 85 percent right on the first try. Flagged questions are fixed or swapped for a spare in the next update. A question needs enough answers before it is judged, so early flags are hints only.

### Missed questions

- A missed question returns at the start of the next session, up to three at a time.
- Answered right, it leaves the queue. Answered wrong, it returns once more, then leaves.
- Review never blocks the day's reading or the unlock.

### Volume for v1

- 40 articles, 120 approved questions, about 360 drafted.
- At a rough three minutes a question, each checker needs about six hours for the first pass.

---

## 6. Text pipeline

### Where the text comes from

- Project Gutenberg and CCEL both carry the English Dominican Province translation as plain text or HTML, split by part.
- Both label it as the Benziger Brothers 1947 printing of that translation. Settings in the designs says "1920". These are the same translation in different printings. Pick one label and use it everywhere.
- It is described as public domain in the United States. Its status in other countries is not confirmed here (see open question 12).
- The Gutenberg files include a volunteer's corrections in square brackets. Decide once whether to keep or strip them.

### How it gets into the app

1. **Download** from Gutenberg. Save the raw files and never edit them by hand.
2. **Parse** with a script into questions, articles, and passages (objections, on the contrary, answer, replies).
3. **Self-check counts.** Each question's opening line says how many articles it has. The script confirms it found that many, and that every article has matching objections and replies.
4. **Cross-check** every article against the CCEL copy. Any difference goes on a list for a person to settle against a scan of the printed book.
5. **Add structure by hand:** the treatise list and the concept tree for Happiness.
6. **Add terms.** AI drafts key terms, plain definitions, and examples. People check them.
7. **Run the quiz system** (section 5).
8. **Build** one content file that ships inside the app, with a version number.

### How quotes get checked

| Kind of quote | Machine check | Person check |
| --- | --- | --- |
| The Summa text itself | Two sources compared word for word | Only where the two differ |
| A line from the Summa used in a quiz or term card | Must match the article text exactly. Stored as a pointer. The build fails if it does not match. | Covered by the two quiz checks |
| Outside sources (Aristotle and others) | Must match a saved public-domain source file exactly | Once against a page scan. Record translator, edition, year, and location. |

Each outside translation needs its own public-domain check.

---

## 7. The Screen Time lock

### What Apple allows

- **Permission.** The user approves once with Face ID or passcode. They can turn it off at any time in the Settings app, or by deleting Summa App. The lock is a commitment tool, not a real cage.
- **Choosing apps.** Apple shows its own picker sheet. It cannot be restyled. The app never learns which apps were picked. It can show a count ("4 apps and 1 category") and Apple-drawn icons, which matches the design.
- **The shield.** Only these can change: background color and blur, icon, title, subtitle, two button labels, and the main button's color. The designed shield fits inside this.
- **Shield buttons.** A button can do one of three things: nothing, close the locked app, or redraw the shield. It can also run a little code in the background. It cannot open Summa App.
- **Unlocking and re-locking.** The app can lift the shield the moment the session is done. Re-locking the next day needs a background helper that Apple wakes on a schedule.

### What needs to be built

- Three small helper targets next to the main app: one draws the shield, one handles its buttons, one re-locks on schedule.
- A shared storage group so the helpers can read the next article's title and minutes.
- "Read now": the button helper closes the locked app and posts a local notification. Tapping it opens today's lesson. This needs notification permission, so ask for it during signup with a plain reason.
- Testing on a real iPhone. Plan on the simulator not being enough.

### Approvals needed

- **Family Controls (Distribution) entitlement.** The development version works on your own phone right away. TestFlight and the App Store need Apple to approve a request form.
- The form needs an app record and bundle ID to exist first. The app does not have to be finished.
- Developers report waits from a few days to more than a month, and Apple staff acknowledged a backlog in May 2026. **Send the request in week one.**
- Approval now covers the whole developer team, so the helpers do not need separate requests.
- A paid Apple Developer Program account is required.
- In App Review notes, explain the lock plainly: it is self-chosen, optional, and can be turned off.

### Risks

| Risk | How bad | What to do |
| --- | --- | --- |
| **The morning re-lock can fail.** Many developers report the scheduled helper sometimes does not fire, including on recent iOS versions. | High | Re-apply the lock every time Summa App opens. Use the daily reminder as a backstop. Test for a full week in Milestone 0. |
| **Notifications are off.** If the user denies notifications, "Read now" only closes the locked app. | Medium | Change the shield subtitle to "Open Summa App to read" when notifications are off. |
| **Entitlement approval is slow.** | Medium | Request in week one. Build everything else while waiting. |
| **User gets stuck.** Full minutes are needed to unlock. On a bad day the apps stay locked. | Medium, product risk | Decide whether a freeze day also unlocks (open question 2). |
| **Content runs out.** When the section is finished there is nothing to read, so nothing can unlock the apps. | High if missed | The lock must switch off by itself when no lesson is left (open question 1). |
| **The lock is easy to turn off.** | Low | Accept it. Say so honestly in the app. |
| **Shield text is short.** Long article titles may be cut off. | Low | Keep the subtitle to the title and minutes, and test the longest title. |

---

## 8. Does v1 need a backend?

**No. v1 has no server and no accounts.**

| Need | How v1 covers it |
| --- | --- |
| Text and lessons | Shipped inside the app. New sections arrive in app updates. |
| Saving progress | On the phone with SwiftData |
| Backup and a new phone | The user's own iCloud, through CloudKit's private database |
| Anonymous quiz counts | CloudKit's public database. Confirm the write rules in Milestone 9. If it proves awkward, this is the one place a small outside service might be needed. |
| Reminder and shield notification | Local notifications |
| App lock | All on the phone |
| Usage numbers | App Store Connect's built-in analytics |

Dropping sign-in removes three things from the earlier plan: the sign-in wall that Apple's review guideline discourages, the "Delete account" requirement, and the token-revoking cloud function.

Things to keep in mind:

- A reader who is not signed in to iCloud still gets full use of the app, with progress saved on the phone only.
- Add a privacy line in Settings and on the App Store page about the anonymous counts.

### What a backend would be for later

- Accounts and groups: parish, class, club.
- Shipping new lessons without an app update.
- Subscription checks across devices, if the paywall needs more than StoreKit gives.

---

## Design flags

### Changes the 15 decisions force

No new screens are designed here. These are existing screens or states that no longer match.

| Screen | What changed | What is needed |
| --- | --- | --- |
| Welcome | No sign-in | The Sign in with Apple button becomes a plain start button |
| Signup path | Tour and path choice deferred | Skip this screen in v1 |
| Quiz | Three choices, not four | Remove one choice |
| Quiz, wrong answer | Feedback now includes a why sentence | Add one line of text |
| Quiz, right answer | Feedback shows on right answers too | A right-answer version of the feedback screen |
| Start of session | Missed questions come first | Reuses the quiz screens, with a small "From last time" label |
| Between articles | A session can hold several articles | A hand-off from one quiz to the next article's term cards |
| Top bar "9 min" | Now means minutes left in the session | Same look, new meaning |
| Done and streak | "Article 3 read" may be several articles | Wording for more than one |
| Streak | Weekly freeze | A way to show a frozen day in the week row |
| Today, Map, signup pace | "On pace to finish December 2028" assumed the whole Summa | Open question 6 |
| Settings | Account section, Plan row, Path row | Remove all three |
| Section finished | Readers will finish in about two weeks | A "more is coming" state (open question 1) |

### Hard or impossible as drawn

| Screen | Problem | Simplest fix |
| --- | --- | --- |
| Today's screen | It shows the three-tab bar with no tab selected. The built-in tab bar always has one selected. | Show Today on top of the tabs at launch, with its own row of three buttons |
| Tab bar | On iOS 26 the built-in tab bar takes Apple's glass look, not the flat drawn style | Accept Apple's look, or build a simple custom bar |
| Answer screen | The drop cap. SwiftUI text cannot wrap lines around a large first letter. | Use a raised first letter that sits on the first line |
| Answer screen | "Exodus 3:14" is pulled out as its own caption. In the source text, citations sit inside the sentence in many formats. | Leave citations inline as the translation prints them |
| Mastery tree | The fan layout needs a hand-set position for every concept | v1 tree covers only Happiness concepts. Store each node's ring and angle in content. |
| Tappable terms | Every article needs its terms tagged | Script matches a fixed glossary, person spot-checks |
| Rose window | The drawing must work for any number of articles | Happiness questions all have eight, so v1 is easy. Build it to take any count anyway. |
| Intention screen | Prayer checkbox with the prayer screen deferred | Hide it |
| Intention screen | The minutes slider starts at 0 | Open question 10 |

---

## 9. Open questions only you can answer

In order of how much they block.

1. **When Happiness is finished.** A 15-minute reader gets there in about two weeks. Does the lock switch off? Does the streak pause? What does the app say?
2. **Freeze days and the lock.** Does a freeze only save the streak, or does it also unlock the apps for that day? If not, a missed day still leaves apps locked.
3. **Tour and path screen.** Is it right that both wait until after v1?
4. **Book in v1.** The whole text of Parts I to III, or only Happiness? The whole text is cheap to add but needs the full cross-check.
5. **Map in v1.** The whole cathedral with one window lit, or hold the Map tab until more sections exist?
6. **Finish date.** With one section, does "On pace to finish" mean this section, or is it hidden?
7. **The Aquinas reader.** Who is it, and how many hours a week can they give?
8. **Mastery rule.** What moves a concept from Met to Learning to Mastered, and what makes one Locked? Is every key term also a concept on the tree?
9. **The clock.** Do term cards and quizzes count toward the minutes? This plan assumes yes.
10. **Smallest session.** The slider starts at 0. Is the minimum 5 minutes, or simply one article?
11. **Day boundary.** Does a day end at midnight or later (say 3 AM)? What happens to a streak when someone changes time zones?
12. **Countries.** Launch in the United States only until the translation's status elsewhere is confirmed?
13. **Apple account.** Is there a paid Apple Developer account yet, and is it in your name or a company's?
14. **Next section.** Which section follows Happiness, so its questions can be in the pipeline before launch?

---

## Sources

- [Apple: Family Controls framework](https://developer.apple.com/documentation/familycontrols)
- [Apple: ShieldConfiguration](https://developer.apple.com/documentation/managedsettingsui/shieldconfiguration)
- [Apple forums: opening the parent app from a shield](https://developer.apple.com/forums/thread/719905)
- [Apple forums: Family Controls distribution timeline](https://developer.apple.com/forums/thread/809190)
- [Apple forums: entitlement backlog, May 2026](https://developer.apple.com/forums/thread/826427)
- [Apple forums: monitor extension fails to launch](https://developer.apple.com/forums/thread/745035)
- [Apple forums: schedule not firing on iOS 26.3.1](https://developer.apple.com/forums/thread/819224)
- [Apple: offering account deletion](https://developer.apple.com/support/offering-account-deletion-in-your-app)
- [Project Gutenberg: Summa Theologica, Part II-II](https://www.gutenberg.org/ebooks/18755)
- [CCEL: Summa Theologica](https://www.ccel.org/ccel/aquinas/summa/home.html)
- [Haladyna, Downing, Rodriguez (2002): multiple-choice item-writing guidelines](https://experts.umn.edu/en/publications/a-review-of-multiple-choice-item-writing-guidelines-for-classroom/)
- [Rodriguez: three options are optimal](https://u.osu.edu/cvmofficeofteachingandlearning/2018/02/02/how-many-options-should-a-multiple-choice-question-have-maybe-just-3/)
- [Little: competitive wrong answers and related material](https://escholarship.org/content/qt6w80f5c3/qt6w80f5c3.pdf?t=op2lih)
- [Menze, Radović, Seidel (2026): AI-assisted question writing and automation bias](https://www.frontiersin.org/journals/computer-science/articles/10.3389/fcomp.2026.1831250/full)
- [Frontiers in Medicine (2026): AI models judging question quality](https://www.frontiersin.org/journals/medicine/articles/10.3389/fmed.2026.1866674/full)
- [Generate-then-validate question pipeline](https://www.arxiv.org/pdf/2512.10110)
- [Brysbaert (2019): reading rate](https://www.Gwern.net/doc/psychology/linguistics/2019-brysbaert.pdf)
- [Duolingo: improving the streak](https://blog.duolingo.com/improving-the-streak)
