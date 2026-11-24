# Summa App: Visual Direction

Last updated: November 23, 2026

Design canvas: https://claude.ai/artifact/BJHrmE6Q4h9KpJEnTmP8L5

The canvas has two pages. "Final screens" holds the 19 current screens in three rows: Signup, The daily loop, and The three tabs. "Archive" holds retired and parked screens.

## The vibe

Medieval and geometric, but modern. Bright solid covers, medieval geometric patterns, and big serif text. It should feel like a mystery from a cathedral, drawn with clean lines. The inspiration was print magazine covers with tile patterns, architectural line drawings, and a page from a medieval book of hours.

## Colors

| Role | Color | Hex |
|---|---|---|
| Background on light screens | Eggshell | #f0ead6 |
| Lighter fill for cards and fields | Light eggshell | #fbf8ee |
| Accent, and background on the dark "cover" screens | Deep green | #1e4d3b |
| Reading text and titles on light screens | Dark brown | #2a2020 |
| Quiet small text, such as minutes and counts | Soft brown | #6b5d55 |
| Hairlines between rows | Tan | #d3cbb0 |
| Stained glass | Orange, gold, blue | #e4572e, #f4b942, #2b45c8 |

Rules:

- Reading text stays dark brown. Green goes only on small things: labels, rules, key term underlines, step markers, and buttons.
- The stained-glass colors appear only in the Map's windows.
- Right and wrong in the quiz are shown with icons and labels, not red.
- Teal (#6ec3c4) was the earlier scheme. It is retired.

## Type

- Display: Gloock, for titles, big numbers, and buttons.
- Text and labels: Source Serif 4.
- Small labels are uppercase with wide letter spacing.
- Reading text is 18px with generous line spacing.

## Copy

- Keep words short and plain. Say what the thing is.
- Avoid cute matched phrases and extra lines of explanation.
- Labels are one or two words: "Objections," "Answer," "Replies," "Uses," "Time," "Intention."
- Section labels are in English. Latin labels were tried and dropped.

## Shared parts

- **Section label:** a small green uppercase label with a thin green line running to the right.
- **Location line:** "Part I, Question 2, Article 3" in green uppercase, with small diamonds between the parts.
- **Step diamonds:** a row of diamonds joined by short lines at the top of a flow. Filled means done or current. Outline means still ahead.
- **Main button:** full width, square corners, filled, with a thin dark edge under it so it looks pressable. On dark screens the face is eggshell with a darker eggshell edge. This is the only 3D element in the app.
- **Locked button:** the same button as a flat outline. It fills in and turns 3D when it unlocks.
- **Pinned bottom:** on lesson and quiz screens the button sits at the bottom, with a thin progress line along the top edge of that area. The area is the same eggshell as the page.
- **Pull quote:** a green rule down the left side with the quote in larger italics and a small source line under it. This is only for quoted text.
- **Drop cap:** the answer step opens with its first letter in a green square with a thin inner border.
- **Drag bar:** a bar with a green fill and a diamond handle, used to set minutes.
- **Progress bar:** an outlined bar with a green fill, used on the Map.
- **Status diamond:** solid for read or mastered, a dot inside for in progress, outline for not started, dashed grey for locked.
- **Tappable concept:** key terms in reading text have a dotted green underline. Concept names on the concept page are green with a solid underline.
- **Nav bar:** three tabs (Map, Book, Mastery) with line icons. The active tab is a filled block. The others are plain text with a line above the bar. Focused screens such as lessons, the quiz, and the Book article page have no nav bar.
- **Tile band:** a thin strip of the four-petal tile pattern across the top of the tab screens.
- **Motifs:** diamonds, pointed arches, rose windows, and the four-petal tile pattern.

Depth: shadows, floating panels, glass, and pressed-in shapes were tested and dropped. Only the 3D main button was kept.

## Signup

- **Choose your path:** two large choices with a small line drawing each. The picked one fills green.
- **Set your pace:** a big green number, "minutes a day," the drag bar, and the finish date under a "Finish date" label.
- **App lock:** a line drawing of a pointed cathedral door with a diamond lock, two plain rows (locked apps, and when they unlock), and the main button.

## The daily loop

1. **Question screen:** deep green background with everything else in eggshell. A tile pattern frames a stepped clearing. Inside: a small label, a big title, the streak line between two short rules, a rose window with one lobe per article, today's article, and Begin. Read lobes are solid and today's lobe is outlined with a double ring.
2. **Minutes and intention:** a big number that starts at 0, the drag bar, a text box for the intention, and a prayer checkbox. Begin is locked until both are set.
3. **Key term card:** a card drawn as the top of a small stack. Latin in small italics, the term in big type, a plain meaning, an example, and a quote from today's article.
4. **Objections:** the reading page. Close button, step diamonds, and minutes at the top. Green lead-ins for "Objection 1." and "Objection 2."
5. **Answer:** "On the contrary" as a pull quote, then "I answer that" as a label, then the drop cap paragraph. A plain "Keep reading" button and a locked Replies button sit at the bottom.
6. **Replies:** the same page with green "Reply to Objection" lead-ins and a locked Quiz button.
7. **Quiz:** the question in display type and four full-width answers with diamond markers. The picked answer fills green.
8. **Quiz, wrong answer:** the right answer fills green with a check. The user's pick has a thick dark border and an X. The line from the text appears as a pull quote.
9. **Done and streak:** deep green. A round window holds the streak number, with seven small diamonds for the last week and an "apps are unlocked" line.
10. **Question screen, filled in:** the same question screen with the new lobe solid and the next reading named at the bottom.

## The three tabs

- **Map:** a cathedral wall inside one tall pointed arch, with four rows of arched windows. Part I is at the bottom and Part III is at the top. Each window is one treatise. Read windows fill with stained-glass color, unread ones are thin outlines, and the current one is solid green. A progress bar and the finish date sit under the title.
- **Book, contents:** search at the top, then the four parts as rows that open to show their questions.
- **Book, question:** the question's name in big type and a tall row for each article.
- **Book, article:** the whole article on one scrolling page, with the same labels, lead-ins, and pull quote as a lesson. No steps, no quiz, no nav bar.
- **Mastery, skill tree:** one branch at a time, chosen from tabs across the top. Concepts are diamonds laid out as a fan on three faint arcs, with the root at the bottom. Lines run along an arc and then straight out. A card under the tree names the picked concept.
- **Mastery, concept page:** the name with its Latin in parentheses, a line of three diamonds for what it builds on and leads to, the source quote, and a "Uses" list of articles.

## Still open

- Whether the light screens get a paper grain. A two-layer grain was built on one Map variant, now in the Archive.
- The other two signup screens still have question titles and "Your path" and "Your pace" labels, which may need the same plain-copy pass as the app lock screen.
- The Supplement is not on the Map.
- The skill tree has no look yet for a "rusty" concept.
