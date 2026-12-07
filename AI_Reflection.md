# Peter Scott, Summa AI_Reflection.md


## Prompts

-Replace SummaTabBarView with TabView { Tab("Title", systemImage:) { } } in RootView and remove it from the 7 screens that add it. Plan and give me the plan before you execute. 

-Rewrite BookmarksView as a List with a ForEach, .listStyle(.plain), and .swipeActions with a Delete button that removes the bookmark through AppModel. Change nothing else. Plan first and give me your steps to approve.


- Make the selected tab in the nav bar dark green. Plan and report wait for approval. 


## Result



- Summa is a SwiftUI iPhone app that serves the Summa Theologiae as daily lessons. It has three tabs (Map, Book, Mastery), email and password sign-in with Firebase Authentication, and saves the reader's progress in Cloud Firestore.
- I made changes made after that review. I had AI plan each one first and started only after I approved
  - Bookmarks became a List with .swipeActions 
  - A TabView with Tab("Title", systemImage:) 
  - Main buttons use .buttonStyle(.glassProminent) 
  - Settings opens as a .sheet 
  - Small fixes (CLS-25): Button(role: .cancel) and Button(role: .confirm) in the Profile toolbar, localizedStandardContains in the Book search, the word final removed from three classes, and a #Preview added to three small views.


## What I learned

AI had a great use of ENUMS with THEME. It stored all the custom colors with THEME, and simply called the enum whenever it used the apps colors. 

One of the most impressive feats AI generated was the cathedral view that holds all the treatises. 

The view takes place in a single struct called "cathedral walls view". It holds the numbers and windows for each row and window. Then it makes an array of rows. Then it generates a canvas for a blank sheet which it can draw on. It then created a variable scale and uses cotext.scaleBy() to make sure it fits all phones (scaledToFit() doesnt work here bc it doesnt work on non-predetermined shapes). It then uses var outer = Path() to draw the cathedral. Stroke then makes the drawing visible. Then it uses a for loop to draw in all the windows, which calls the function window shape that takes a width float and returns a path. Then an if statement deciedes if its gold or green—gold isn't currently visible, bc the app only has one treatise (window). The text is then added with context.draw(label, ar CGPoint:...). It then adds accesibility element and accesiblity label. 

## What I changed / distrusted

AI generated lots of its own custom things like custom buttons and text boxes. I replaced the vast majority of these with apples own custom UI such as glass prominent buttons.

AI added a whole set of files for time which were uneeded and I changed.

I was also suspicious of the scaling feature in the cathedralView, but AI explained its necessity to me as explained above. 
