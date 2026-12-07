# Summa App: Concept v1

Last updated: November 23, 2026

See also: "summa-app-visual-direction.md" for colors, type, and what each screen looks like.

## The idea

A consumer iPhone app that makes reading the Summa Theologiae a daily habit. The user reads the original text, one article at a time, on a map like Duolingo's. The app locks chosen apps until the day's reading is done.

The mission is to read the whole Summa. Reading the original text is the main focus of every lesson. Every other feature serves the reading.

## Who it is for

- First: curious Catholics who are new to Aquinas.
- Tone: Catholic, but welcoming to anyone.
- Later: groups such as parishes, classes, and clubs.

## Decisions locked so far

| Topic | Decision |
|---|---|
| Platform | iPhone only for v1 |
| Text | The original, in the 1920 English Dominican Province translation (public domain) |
| Lesson size | One article per lesson |
| Lesson hook | The yes-or-no guess before reading is parked for now. A screen is designed but it is out of the loop. |
| Key terms | Cards before the lesson, tap-to-define in the text, and review of old terms later |
| Term definitions | Taken straight from the original source where possible (see "Key term definitions" below) |
| After reading | A 3-question quiz |
| Wrong quiz answer | Show the right answer and the exact line from the text it came from |
| After the quiz | A short "Done" screen with the streak, then the question screen with the new lobe filled in |
| Game loop | Streaks plus filling in the map. No leagues. |
| App blocking | Chosen apps stay locked until today's lesson is done |
| Before each session | The user sets minutes and types an intention. Both start blank every day and both are required before Begin unlocks. A prayer before study is an optional checkbox. |
| AI | AI drafts short recaps and a person checks them. No open chat tutor at launch. |
| Social | Solo for now, groups later |
| Money | Free tour, subscription for the whole Summa |
| Starting point | The user picks at signup: the 30-day tour or the whole Summa |
| Tour order | God first, following Aquinas's own order |
| Book view | The whole Summa can be opened and read as a plain book |
| Mastery | A skill tree of concepts that fills in as the user reads |
| What counts | Only lessons count toward the streak, the map, mastery, and the app unlock. Book view reading does not. |
| Reading more | After today's session is done, the question screen shows the next article with a "Keep reading" button. Each tap is one extra lesson. It moves the map, mastery and the finish date. The streak still grows by one a day. |
| First screen each day | Today's question screen, with Begin one tap away. The Map is one tap back. |
| Map detail | The smallest piece on the whole-Summa Map is a treatise, about 33 in all |
| Signup | Create an account, choose a display name, then three steps: choose a path, set a pace, choose apps to lock |
| Map to lesson | Tapping a window on the Map opens that treatise. It lists its questions, and tapping one opens the question screen. |
| Treatise window | On the treatise screen the window has one pane per question, and each pane colors in when its question is done. |
| Locked app screen | Shown by Apple when a locked app is opened. It says "Locked until you read" with today's article. "Read now" sends a notification that opens the app. |

## The three main sections

- **Map:** the daily lessons and the path through the Summa.
- **Book:** the whole Summa as a plain book.
- **Mastery:** the skill tree of concepts the user has learned.

## Signup

Before the three steps, the reader creates an account with an email and a password, or signs in to one they already have. A new reader then types a display name. The account is what lets their reading follow them to another phone (decided 2026-11-30, `docs/firestore-prd.md`).

1. **Choose your path:** the whole Summa or the 30-day tour. The user can switch later.
2. **Set your pace:** drag one bar to pick minutes a day, from 5 to 60. The finish date updates as the bar moves.
3. **App lock:** pick apps with Apple's Screen Time picker. The apps unlock after today's article.

## The daily loop

1. Open the app to today's question screen and tap Begin.
2. Set today's minutes and type an intention.
3. Learn 3 to 5 key terms on cards.
4. Read the article in three steps: the objections, the answer, the replies.
5. Take a 3-question quiz.
6. See the "Done" screen: the streak grows and the apps unlock.
7. Land back on the question screen, with today's lobe filled in. The map, the skill tree, and the finish date update.
8. To read more, tap "Keep reading". The next article opens straight away as a full lesson, with no minutes or intention to set. This can be done as many times as the reader likes.

## Rules that keep the text first

- Reading takes most of each lesson. Cards and the quiz stay under 2 minutes total.
- The quiz asks only about what the text says, so skimming fails.
- The map and the streak advance only when the article is read.
- The plain-words recap stays hidden until after the quiz, and it is short.
- The reading screen is clean: just the text in big type, with no points or pop-ups.
- Nothing is cut from an article. Every objection and reply is there.
- Mastery can only be earned by reading the articles where a concept appears.

## Key term definitions

Requirement: a term's definition should come straight from its original source, not from a new summary.

- For most of Aquinas's technical terms the source is Aristotle. Examples: act and potentiality, form and matter, the four causes, substance and accident.
- Other terms come from other authors Aquinas cites, such as Augustine, Boethius, or Pseudo-Dionysius, or from Aquinas's own definitions elsewhere in the Summa.
- Use open-source, public-domain texts and translations, so the quotes are free to use.
- Each card shows the quoted definition with its author and work.
- A short plain-words line can sit under the quote to help new readers, but the quote leads.
- The card can still end with a line from today's article that uses the term.

Not started yet. Work to do:

- List the key terms for the first lessons and find the original source for each.
- Find public-domain editions of those sources, such as older English translations of Aristotle.
- Decide what a card shows when no short, clear original definition exists.

## Two paths

### The whole Summa

- The full map, in Aquinas's order, starting at Part I, Question 1, Article 1.
- About 3,000 articles in all.
- The full text is loaded at launch, since it is free to use.
- Cards and quizzes are written in order and released ahead of users. At one article a day, a user needs about 30 new lessons a month.
- The home screen shows the percent of the Summa read.

### The 30-day tour

A short lane for people who want a taste first. Six units of five articles.

**Unit 1: God**
- I q.2 a.2: Can God's existence be proven?
- I q.2 a.3: Does God exist? (the Five Ways)
- I q.25 a.3: Is God all-powerful?
- I q.20 a.1: Is there love in God?
- I q.48 a.1: Is evil a real thing?

**Unit 2: The human person**
- I q.75 a.6: Can the soul die?
- I q.76 a.1: Is the soul the form of the body?
- I q.83 a.1: Do we have free will?
- I-II q.1 a.1: Do humans always act for a goal?
- I-II q.19 a.5: Must we follow a mistaken conscience?

**Unit 3: What makes us happy?**
- I-II q.2 a.1: Is happiness found in wealth?
- I-II q.2 a.4: Is it found in power?
- I-II q.2 a.6: Is it found in pleasure?
- I-II q.2 a.8: Is it found in any created thing?
- I-II q.3 a.8: Is it found in seeing God?

**Unit 4: Virtue**
- I-II q.55 a.4: What is a virtue?
- I-II q.61 a.2: Are there four main virtues?
- I-II q.64 a.1: Is virtue a middle path?
- I-II q.62 a.1: Are there virtues that come from God?
- II-II q.23 a.1: Is charity a friendship?

**Unit 5: Law**
- I-II q.90 a.4: What is a law?
- I-II q.91 a.2: Is there a natural law in us?
- I-II q.94 a.2: What does the natural law command?
- I-II q.95 a.2: Do human laws come from natural law?
- I-II q.96 a.4: Must we obey unjust laws?

**Unit 6: Christ**
- III q.1 a.1: Was it fitting for God to become man?
- III q.1 a.2: Was it needed to save us?
- III q.46 a.3: Was the cross the best way?
- III q.53 a.1: Did Christ have to rise?
- III q.75 a.1: Is Christ truly present in the Eucharist?

The citations were written from memory and the question wording is a paraphrase. Check each one against the translation before building.

## The finish date

- At signup, the user drags a bar to pick minutes per day. The finish date changes live.
- Each day, the user sets today's minutes before reading.
- The Map shows the date beside the progress bar.
- Reading extra pulls the date closer. A missed day pushes it back. Extra reading is done with "Keep reading" after the day's session.
- The tour shows the same thing, counted in days.

How the math works:

- Count the words left, not the articles left, since articles vary a lot in length.
- Start with a set reading speed. Switch to the user's real speed after a week.
- Add about 2 minutes per article for the cards and the quiz.

Rough finish times, assuming about 1.8 million words and slow, careful reading. Count the real text before trusting these.

| Minutes a day | Time to finish |
|---|---|
| 10 | About 3 years |
| 15 | About 2 years |
| 20 | About a year and a half |
| 30 | About 1 year |

## Book view

The whole Summa, open to read like a book at any time.

- A contents screen: the four parts open to show their questions. Search sits at the top.
- Tapping a question opens a list of its articles.
- Tapping an article opens the whole article on one long scrolling page, with no steps and no quiz.
- Search by word or by citation, such as "I-II q.94 a.2".
- Bookmarks, and a text size control on the article page.
- Tap any key term to see its definition, the same as in lessons.
- A diamond beside each question and article shows if it is read, in progress, or not read.
- The article page has no "Start this lesson" button. That was removed.
- Reading here is for browsing and looking things up. It does not count toward the streak, the map, mastery, or the app unlock. Only a finished lesson, with its quiz, counts.

## Mastery

A skill tree of Aquinas's concepts. It fills in as the user reads, like skills in a video game.

How it is built:

- The concepts are the same key terms used on the cards, so there is no second set of content to write.
- Each concept is a node. Lines join concepts that build on each other. For example, "act and potency" leads to "cause," which leads to "first mover."
- The tree has branches by area: Being, God, the Soul, Human Action, Virtue, Law, Grace, Christ.
- The tree shows one branch at a time, laid out as a fan with the root concept at the bottom.

How a concept levels up:

- **Locked:** not met yet. It shows as a dashed grey shape.
- **Met:** the user has seen its card.
- **Learning:** the user has read it in a few articles and passed those quizzes.
- **Mastered:** the user has read it in many articles and passed its reviews over time.

What a concept page shows:

- The concept's name with its Latin in parentheses.
- A short line of three diamonds: the concept it builds on, the concept itself, and the concept it leads to.
- The definition, quoted from its original source.
- "Uses": the articles where Aquinas uses it, each with its read status.

Why it helps the reading:

- Mastery can only be earned by reading, so the tree is a picture of how much text the user has worked through.
- Locked nodes show what is coming, which gives a reason to keep reading.
- A mastered concept that has not been seen in a long time can show as "rusty" and ask for a quick review.

## Ideas for later

- A "Hard cases" unit (self-defense, war, lying, theft in need) as the first paid extra.
- "Finish by" in reverse: the user picks a date and the app gives the minutes.
- Groups for parishes, classes, and clubs.
- A second translation, if the text is stored apart from the lessons.
- Bring back the yes-or-no guess, with the reveal at the start of the answer step.
- A short list of past intentions to tap, so the daily intention is faster to set.

## Open questions

- What is the app called?
- What does the subscription cost?
- Blocking details: is there an emergency unlock, and what time do apps lock again each day?
- Can a user skip the app lock at signup? The screen has a "Not now" link for now.
- Who checks the quizzes and recaps for accuracy?
- Does the Supplement count toward "the whole Summa"? It was put together after Aquinas died.
- What reading speed does the app assume on day one?
- Is Book view free for everyone, or part of the subscription?
- Who draws the concept tree and decides which concepts build on which?
- Does the next-step button in a lesson stay locked until the reader scrolls to the end? The screens are drawn that way.
- Do term cards advance by button, by swipe, or both? Answer (2026-12-04): by button.
- What does the prayer before study look like, and is it the full prayer or a short form?

## Screens not designed yet

- The paywall where the free tour ends.
- Settings, sign-in, and a daily reminder.
- The prayer before study.

## To do before building

- Apply to Apple for permission to block apps. This takes time, so do it early.
- Get a clean copy of the 1920 translation and count its words.
- Check all 30 tour citations against the text.
- Check every quoted passage in the screen mockups against the real translation. They were typed from memory.
- Find public-domain source texts for the key term definitions.
- Have someone who knows Aquinas well redraw the concept tree. The sample links were made up for the mockup.
