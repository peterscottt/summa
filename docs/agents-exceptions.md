# Approved exceptions to AGENTS.md

Peter approved these exceptions on 2026-11-30. The full plan is in `docs/agents-conformance-prd.md`.

| Rule in AGENTS.md | What Summa does | Why it stays |
|---|---|---|
| Buttons use `.buttonStyle(.glassProminent)` | `MainButtonStyle` and plain custom labels (34 uses) | Visual direction doc; glass needs iOS 26 and Summa targets iOS 18. |
| Tabs are `TabView { Tab(…) }` | Hand-built `SummaTabBar` | Visual direction doc. |
| Text styles, not fixed sizes | `Theme.display(_:)` and `Theme.serif(_:)` with sizes | Visual direction doc. `Font.custom(_:size:)` already scales with the user's text size; STD-29 confirms it with the large-text screenshots. |
| Each screen creates its own ViewModel; no sharing; no `@Bindable` | One `AppModel` in `.environment`, `@Bindable var model = model` in 3 places | The session, clock and store are shared by every tab. |
| No `@MainActor` on a ViewModel | `@MainActor` on `AppModel` | Stays unless `project.yml` already sets main-actor default isolation. Checked: `project.yml` sets `SWIFT_VERSION: "6.0"` and does not set main-actor default isolation, so `@MainActor` on `AppModel` stays. |
| `NavigationLink { } label: { }` only | `NavigationStack(path:)` + `.navigationDestination(for: BookRoute.self)` | The Book tab drives its path from code (`model.bookPath`, the next and previous links), which `NavigationLink { } label: { }` cannot do. |
| No computed `some View` helpers | Three `extension View` modifier functions | They modify a view they are called on. They are not pieces of a long body. |
| Every type in the app project | `SummaKit` Swift package | Peter's decision 3 in the PRD. |
| Swift Testing, never XCTest | `SummaUITests` uses XCTest | UI tests can only be written with XCTest's XCUITest. Unit tests already use Swift Testing. |
| Learned-list only | Generics (`LessonHeader<Center>`), `Shape` and `Path` drawing, `ButtonStyle`, `AttributedString`, `ScrollPosition`, `UserNotifications`, `DragGesture`, `Set`, `UserDefaults` for launch arguments | Peter's decision 2 in the PRD. Each one is explained below. |
| No manager, service or store class on Firebase screens | One `FirestoreUserStore`, used by `AppModel` | Peter's decision 3 in `docs/firestore-prd.md` (2026-11-30): one store class, and SummaKit stays free of Firebase. |
| `@FirestoreQuery` in `ListView` | `getDocuments()` once, right after sign-in | The saved data is read by `AppModel`, not by a view, and `@FirestoreQuery` only works inside a view. |
| Model has `@DocumentID var id: String?` | The records have no `@DocumentID` | The records live in SummaKit, which has no Firebase. Each document's id is a value the record already has (the day, the bookmarked id) or one nobody looks up. |
| Base rule `if request.auth != null` | The rules also check that the reader's id matches the id in the path | Each reader's data is private to them. |
| `ContentView` holds only `signedIn` and `authChecked` | It also makes the `AppModel` for the signed-in reader | The model must be thrown away at sign-out so the next reader never sees the last one's data. |
| saveData() calls Firestore from the view | Views call `AppModel`, which changes memory first and saves in a background `Task` | A Firestore save waits for the server, which never answers in airplane mode; a button that waited would freeze. |

Not a violation, noted so nobody "fixes" it: `foregroundColor` in `Summa/Theme/LessonText.swift` is the `AttributedString` attribute, not the deprecated view modifier. It has no `foregroundStyle` form.

## How the shared AppModel works

`SummaApp` creates one `AppModel` and attaches it to the app with `.environment(model)`. Any view can read that same object with `@Environment(AppModel.self) private var model`. `AppModel` is an `@Observable` class, which is a reference type. So every screen holds the same object and sees the same data. When a value changes, every view that reads it updates. Inside `body`, `@Bindable var model = model` lets a view write `$model.something`. That gives a two-way binding to a property of the shared object.

## Things Summa uses that are not on the learned list

- Generics on a view (`LessonHeader<Center: View>`): the header takes any view for its middle slot, so one header fits many screens.
- `Shape` and `Path`: these draw the custom icons and diamonds from lines and curves instead of using images.
- `ButtonStyle`: this gives every button the same look and press effect in one place.
- `AttributedString`: this is text that can carry colors and links for parts of a sentence.
- `ScrollPosition`: this lets the code read and set where a scroll view is scrolled to.
- `UserNotifications`: this asks permission for, and schedules, the daily reminder.
- `DragGesture`: this detects a finger dragging sideways, for swiping between articles.
- `Set`: a collection that holds each value only once, used where order does not matter.
- `UserDefaults` used to read launch arguments: the testing flags such as `-resetStore YES` are read from it at startup.
- `@Binding`: a view's two-way link to a value its parent owns.
- `.navigationDestination(for:)` with `NavigationStack(path:)`: the Book tab uses these so the code can move to the next or previous article.
- `extension View` modifier functions: these add a custom modifier such as `summaLabel` that any view can call.
- A Swift package (SummaKit): the logic lives in a separate package so it can be tested on its own.
- A protocol with `async throws` functions (`UserStoring`): a list of functions that both the real store and the stand-in store promise to have, so `AppModel` can use either without knowing which.
- `any UserStoring`: the type of a value that can be any store following that protocol.
- Subcollections: a collection inside a document. Each reader's sessions, answers, completions and bookmarks sit inside that reader's own document.
- `getDocument()` and `getDocuments()`: read one document, or every document in a collection, once (not live).
- `whereField(_:isEqualTo:)`: asks Firestore for only the documents whose field has that value.
- `#if DEBUG`: code between this and `#endif` is only built into test builds, never into the App Store build. The testing launch arguments use it.
- The Firebase Local Emulator: a copy of Firebase that runs on the Mac, so tests can create accounts and data without touching the real project.
