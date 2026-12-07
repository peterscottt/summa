# Approved exceptions to AGENTS.md

Peter approved these exceptions on 2026-11-30. The full plan is in `docs/agents-conformance-prd.md`. Last brought up to date on 2026-12-07 (CLS-27), after the tabs, glass buttons and bookmarks list landed.

| Rule in AGENTS.md | What Summa does | Why it stays |
|---|---|---|
| Buttons use `.buttonStyle(.glassProminent)` | The main buttons do (CLS-22). Rows and tiles with their own label views keep `.buttonStyle(.plain)` | `AGENTS.md` lets a button that is a cell with its own label keep the plain style. |
| Text styles, not fixed sizes | `Theme.display(_:)` and `Theme.serif(_:)` with sizes | Visual direction doc. `Font.custom(_:size:)` already scales with the user's text size; STD-29 confirms it with the large-text screenshots. |
| Each screen creates its own ViewModel; no sharing; no `@Bindable` | One `AppModel` in `.environment`, `@Bindable var model = model` in 4 places | The session, clock and store are shared by every tab. |
| `NavigationLink { } label: { }` only | `NavigationStack(path:)` + `.navigationDestination(for: BookRoute.self)` | The Book tab drives its path from code (`model.bookPath`, the next and previous links), which `NavigationLink { } label: { }` cannot do. |
| No computed `some View` helpers | Two `extension View` modifier functions (`summaLabel`, `opensTermCards`) | They modify a view they are called on. They are not pieces of a long body. |
| Learned-list only | `Shape` and `Path` drawing, `AttributedString`, `UserNotifications`, `Set`, `UserDefaults` for launch arguments | Peter's decision 2 in the PRD. Each one is explained below. |
| No manager, service or store class on Firebase screens | One `FirestoreUserStore`, used by `AppModel` | Peter's decision 3 in `docs/firestore-prd.md` (2026-11-30): one store class, and SummaKit stays free of Firebase. |
| `@FirestoreQuery` in `ListView` | `getDocuments()` once, right after sign-in | The saved data is read by `AppModel`, not by a view, and `@FirestoreQuery` only works inside a view. |
| Model has `@DocumentID var id: String?` | The records have no `@DocumentID` | The records are also used by `LocalUserStore`, which has no Firebase. Each document's id is a value the record already has (the day, the bookmarked id) or one nobody looks up. |
| Base rule `if request.auth != null` | The rules also check that the reader's id matches the id in the path | Each reader's data is private to them. |
| `ContentView` holds only `signedIn` and `authChecked` | It also makes the `AppModel` for the signed-in reader | The model must be thrown away at sign-out so the next reader never sees the last one's data. |
| saveData() calls Firestore from the view | Views call `AppModel`, which changes memory first and saves in a background `Task` | A Firestore save waits for the server, which never answers in airplane mode; a button that waited would freeze. |

Not a violation, noted so nobody "fixes" it: `foregroundColor` in `Summa/Theme/LessonText.swift` is the `AttributedString` attribute, not the deprecated view modifier. It has no `foregroundStyle` form.

## How the shared AppModel works

`SummaApp` creates one `AppModel` and attaches it to the app with `.environment(model)`. Any view can read that same object with `@Environment(AppModel.self) private var model`. `AppModel` is an `@Observable` class, which is a reference type. So every screen holds the same object and sees the same data. When a value changes, every view that reads it updates. Inside `body`, `@Bindable var model = model` lets a view write `$model.something`. That gives a two-way binding to a property of the shared object.

## Things Summa uses that are not on the learned list

- `Shape` and `Path`: these draw the diamonds and the stepped frame from lines and curves. (The tab bar icons are SF Symbols now, since CLS-20.) The small icons (chevrons, check, cross, arrow, bookmark, search, person) are SF Symbols.
- `AttributedString`: this is text that can carry colors and links for parts of a sentence.
- `UserNotifications`: this asks permission for, and schedules, the daily reminder.
- `Set`: a collection that holds each value only once, used where order does not matter.
- `UserDefaults` used to read launch arguments: the testing flags such as `-resetStore YES` are read from it at startup.
- `@Binding`: a view's two-way link to a value its parent owns.
- `.navigationDestination(for:)` with `NavigationStack(path:)`: the Book tab uses these so the code can move to the next or previous article.
- `extension View` modifier functions: these add a custom modifier such as `summaLabel` that any view can call.
- A protocol with `async throws` functions (`UserStoring`): a list of functions that both the real store and the stand-in store promise to have, so `AppModel` can use either without knowing which.
- `any UserStoring`: the type of a value that can be any store following that protocol.
- Subcollections: a collection inside a document. Each reader's sessions, answers, completions and bookmarks sit inside that reader's own document.
- `getDocument()` and `getDocuments()`: read one document, or every document in a collection, once (not live).
- `whereField(_:isEqualTo:)`: asks Firestore for only the documents whose field has that value.
- `#if DEBUG`: code between this and `#endif` is only built into test builds, never into the App Store build. The testing launch arguments use it.
- The Firebase Local Emulator: a copy of Firebase that runs on the Mac, so tests can create accounts and data without touching the real project.
- `@Bindable`: this lets a view write `$model.something`, a two-way binding to a property of the shared model.
- `private(set)` and `final`: `private(set)` means anyone can read a value but only its own type can change it, and `final` means no other class may be built on top of it.
- XcodeGen: a tool that builds the Xcode project file from the short text file `project.yml`, so git never has merge conflicts in it.
- Functions kept in properties (`() -> Void`, `@escaping`): the parent hands the child a function, and the child calls it when the button is tapped.
- Enums whose cases carry values, `case let` and `inout`: one value says which step the reader is on and which article it belongs to, so the two can never disagree.
- `JSONEncoder`: this turns the lesson's state into saved data, so a closed app reopens exactly where it was.
- `scenePhase` and `Task.isCancelled`: these tell the app whether it is in front, so the session clock only counts while the app is on screen.
- `.sheet(item:)` with `.presentationDetents`: a sheet that opens when a value stops being `nil`, so tapping a term opens its half-height card without a separate Bool.
- `.id(...)`: a name for a view, so when the name changes SwiftUI builds a fresh view and its `@State` starts over.
- `.transition` and `.zIndex`: a screen slides in when a flag turns true, and `.zIndex` decides which screen is on top.
- `.toolbar(.hidden, for: .navigationBar)`: this hides Apple's navigation bar, so the app can draw its own back link.
- `TabView(selection:)` with `Tab(_:systemImage:value:)`: each tab has a value, so code can switch tabs by changing `model.tab` (the Treatise and Concept screens jump to the Book tab).
- `.toolbarVisibility(.hidden, for: .tabBar)`: this hides the tab bar on the Book article page, which reads full screen.
- `Canvas` and `GraphicsContext`: a view that gives you a blank sheet to draw on, so the rose window is drawn from the data instead of a picture.
- Geometry math (`CGPoint`, `CGRect`, `sin`, `cos`, `.pi`, `CGAffineTransform`): this finds the spots on the screen where the drawings and the skill tree place things.
- `GeometryReader`: this tells a view how much room it was given, for the places that need a real width in points.
- `.onScrollGeometryChange`: this reports how far a scroll view has moved, so the Next button only appears once the reader reaches the end of the text.
- `ScrollViewReader` and `.scrollDismissesKeyboard`: when the keyboard comes up, the screen scrolls so the intention field is not covered, and scrolling hides the keyboard.
- `OpenURLAction`: this lets the app catch a tap on a key term inside the text and open its card instead of Safari.
- Accessibility modifiers and `dynamicTypeSize`: these tell VoiceOver what a drawn shape is, give the UI tests (kept in `~/summa-tests`) a name for each control, and stop some text growing past a size.
- `.map`, `.sorted`, `.reduce`, `.compactMap`, `.first { }` and key paths: these are for loops written on one line.
- `Dictionary(grouping:by:)` and the other dictionary tools: they sort items into buckets by a key and give back an empty array when a key is missing.
- Tuples: a few values bundled without making a struct. They are used only inside `LessonText.swift` and in sorting.
- Custom errors and `throw`: if the content file has a broken quote or quiz, the app refuses to start rather than show it.
- `Comparable`, `Equatable` and `Hashable`: these let a mastery level be compared with `<` and let a value go in a `Set`.
- Extensions on Apple types, `typealias` and a `func` inside a `func`: small Swift tools that add a property to `String`, give a type a second name, and hide a helper inside one function.
- `Calendar`, `DateComponents`, `Date.ISO8601FormatStyle` and `Date(_:strategy:)`: this is the date math behind the 3 AM day rule, the weekly streak freeze and the reminder time. The last two write a day as a key such as `2026-11-24` and read it back.
- `Bundle`, `Data(contentsOf:)` and `FileManager`: these find and read `content.json` inside the app and write the test store to a file.
- Unicode scalars and `String.Index`: a quote is stored as a passage plus a start and end number, so the code cuts the real text at those numbers.
- `split(separator:)` and `replacingOccurrences(of:with:)`: these cut a typed citation like "I-II q.94 a.2" into pieces so the part, question and article can be read.
- The custom search box (`BookSearchFieldView`): a `TextField` with a drawn magnifying glass and a clear button.
- Delete Account (`user.delete()` and `AuthErrorCode.requiresRecentLogin`): this erases the reader's data and then the Firebase account, and handles the error Firebase gives when the sign-in is too old.
- Security Rules past the base rule (`hasOnly`, `.size()`): a reader can only touch documents under their own id, and a profile can only hold five named fields.
- `Slider(value:in:step:)`: the `step:` label is not on the learned list; it makes the minutes slider move 5 minutes at a time.
- `.buttonSizing(.flexible)`: this lets a glass button stretch to the full width of the screen instead of hugging its title. It is on the 15 main buttons.
- `.controlSize(.large)`: this makes a built-in control taller. It is on the same 15 main buttons.
- `List` row modifiers (`.listRowInsets`, `.listRowSeparator(.hidden)`, `.listRowBackground`) and `.scrollContentBackground(.hidden)`: these take away the List's own padding, divider lines and grey background, so the bookmark rows look like the rest of the Book page. They are only in `BookmarksView`.
- `@ScaledMetric`: a number that grows when the reader picks a larger text size. `BookmarksView` uses it for the height of one bookmark row.
- `.scrollDisabled(true)`: this stops the bookmarks List from scrolling by itself, because the Book page around it already scrolls.
- `.environment(\.defaultMinListRowHeight, …)`: this tells a List the smallest height a row may have. Together with `@ScaledMetric` and `.frame(height:)` it gives the bookmarks List a height, because a List inside a ScrollView has none of its own.

## Small things not on the learned list

Found on 2026-12-07 while writing `docs/walkthrough.md`. Each is one word or one line. This list covers the ten files in the walkthrough; other files may hold more of the same kind.

- `.tracking(_:)`, `.textCase(.uppercase)` and `.lineSpacing(_:)`: space between letters, text shown in capitals, and space between lines. `summaLabel` in `Theme.swift` uses the first two.
- `.strokeBorder(_:lineWidth:)`: an outline drawn just inside a shape's edge. The class way is `.stroke` or `.border`.
- `.contentTransition(.numericText())`: the big minutes number rolls like a counter when it changes.
- `.submitLabel(.done)` and `TextField(_:text:prompt:)`: the word on the keyboard's return key, and a placeholder that can be given its own color.
- `.easeInOut(duration:)` and `.snappy(duration:)` inside `.animation(_:value:)`: the speed curve of an animation. `.animation(_:value:)` itself is on the list.
- `.onChange(of:initial: true)`: the same `.onChange`, but it also runs once when the view first appears. `RootView` uses it to start the clock.
- `as?` and `as`: these treat a value as another type. `as?` gives `nil` if it is not that type (`SettingsView` reads the version number this way); `error as NSError` gets Firebase's error number.
- `Self`: inside a type, a short way to write the type's own name, as in `Self.canStart(...)`.
- `.indices.contains(_:)`: checks that a position exists in an array before reading it, so the app cannot crash on a bad index.
- `.trimmingCharacters(in: .whitespacesAndNewlines)`, `.rounded(.up)`, `min(_:_:)` and `max(_:_:)`: cut spaces off the ends of a String, round a number up, and pick the smaller or larger of two numbers.
- `@discardableResult`: tells Swift it is fine to call a function and ignore what it returns.
- `// MARK:`: a comment that makes a heading in Xcode's jump bar. It does nothing when the app runs.
- `DocumentReference`, `CollectionReference` and `snapshot.data(as:)`: Firestore's names for "one document's address" and "one collection's address", and the call that turns a document that was read into one of the app's structs.

