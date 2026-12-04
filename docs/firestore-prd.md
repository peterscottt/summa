# PRD: Move Summa's saved data from SwiftData to Cloud Firestore

Written 2026-11-30. Based on the code at commit `73252e5`.

**Status, 2026-12-03:** FS-01 to FS-10 are built and committed, and FS-11's documents are updated. Everything was checked on the stand-in store and the Firebase Local Emulator. The hand test on the live project was started on 2026-12-04: steps 1, 2, 5 and 6 passed; steps 3 and 4 (working offline) were skipped and are not run (see FS-11).

Rule from Peter (2026-11-30): Firebase is used for any database.

## 1. Goal

Everything Summa saves about a reader (settings, daily sessions, finished lessons, quiz answers, bookmarks) lives in Cloud Firestore under that reader's account. The reader signs in with an email and a password. SwiftData is removed. The app still works with no connection once the reader has signed in on that phone.

Done means:
- A reader can create an account, do a session, delete the app, reinstall, sign in, and find their progress, streak and bookmarks.
- With the phone in airplane mode, a signed-in reader can do a full session and nothing is lost when the connection returns.
- One reader cannot read or write another reader's data (checked against the Security Rules).
- No file in the repo imports SwiftData.
- The unit tests and the full UI suite pass.

## 2. Decisions Peter made (2026-11-30)

| # | Question | Answer |
|---|---|---|
| 1 | Sign-in | Email and password, the course shape: a front-door view that shows `LoginView` or the app. |
| 2 | Role of Firestore | It replaces SwiftData. Firestore's own offline cache covers working without a connection. |
| 3 | Code shape | One store class, in the app target. SummaKit stays free of Firebase. |
| 4 | Tests | Tests use a stand-in store with the same functions. A few extra tests check the real Firestore store against the Firebase emulator. |

## 3. Decisions made while writing this PRD (all seven confirmed by Peter, 2026-11-30)

- **This runs after the conformance work** (`docs/agents-conformance-prd.md`). Both rewrite `AppModel` and move files. Ticket prefix `FS-`. FS-01 and FS-02 touch only SummaKit, so they are built early on branch `claude/firestore-aaba55`, cut from `main`. That branch is rebased onto the conformance work once STD-29 is done, and FS-03 onward waits for that.
- **No data migration.** Summa has not shipped, so no reader has SwiftData on a phone worth carrying over. Simulator data is thrown away.
- **The stand-in store saves to a small JSON file, not only to memory.** Several UI tests quit and relaunch the app to check that a session resumes. A memory-only stand-in would forget everything between launches.
- **The app loads a reader's data once, right after sign-in, and keeps it in `AppModel`.** After that the screen updates from memory first and the write to Firestore follows in a `Task`. Reason: a Firestore write waits for the server's answer, which never comes in airplane mode. If a button waited for it, the session would freeze offline.
- **Records carry no `@DocumentID`.** That wrapper needs the Firebase package, and the record structs live in SummaKit. Each document's id is either a value the record already has (the day key, the bookmark's target id) or one nobody needs to look up (answers and completions are only ever added and listed).
- **Account deletion is in scope** (FS-09). Apple requires any app that lets people create an account to let them delete it inside the app.
- **The firebase-ios-sdk package is added** with only `FirebaseAuth` and `FirebaseFirestore`. AGENTS.md says to ask before adding a package; asking for Firestore is taken as that yes. There is no Apple framework that talks to Firestore.

## 4. What changes for the reader

| Today | After |
|---|---|
| Opens straight to Welcome, then Today | First launch shows a sign-in screen. Create account or sign in, then Welcome, then Today. |
| Data lives on the one phone | Data follows the account to any phone |
| Deleting the app erases everything | Deleting the app keeps everything; "Delete account" in Settings erases it |
| No connection ever needed | A connection is needed once, to sign in. After that the app works offline. |

Rules in `CLAUDE.md` that this reverses: "No server, no sign-in." FS-11 rewrites that line.

## 5. Design

### 5.1 Where things live

```
SummaKit (no Firebase)
  Store/Records.swift        five plain Codable structs (were @Model classes)
  Store/UserStoring.swift    the list of functions any store must have
  Store/LocalUserStore.swift the stand-in: same functions, saves to a JSON file or memory

Summa app target
  App/FirestoreUserStore.swift   the real store: same functions, talks to Firestore
  App/AppModel.swift             holds `store`, no longer knows which kind it is
  ContentView.swift              front door: ProgressView, LoginView, or RootView
  Screens/Login/LoginView.swift  email, password, Sign In, Create Account, alert on failure
```

### 5.2 Firestore layout

Every path starts with the signed-in reader's id, so one rule protects all of it.

| Path | Document id | Holds |
|---|---|---|
| `users/{uid}` | the reader's uid | settings: `defaultMinutes`, `startDate`, `textSizeStep`, `reminderOn`, `reminderMinuteOfDay`, `lockOn`, `measuredWordsPerMinute` |
| `users/{uid}/sessions/{dayKey}` | the Summa day key | `minutesSet`, `intention`, `startedAt`, `activeSeconds`, `isDone`, `engineState` |
| `users/{uid}/completions/{auto}` | made by Firestore | `articleID`, `sessionDayKey`, `finishedAt`, `secondsSpent` |
| `users/{uid}/answers/{auto}` | made by Firestore | `questionID`, `questionVersion`, `chosenIndex`, `isCorrect`, `answeredAt`, `isReview` |
| `users/{uid}/bookmarks/{targetID}` | the question or article id | `createdAt` |

| `profiles/{uid}` | the reader's uid | the public profile: `displayName`, `joinedAt`, `streakCount`, `articlesFinished`, `showsProgress` |

A collection inside a document (a subcollection) is new: it is a list of documents that belongs to one parent document, here one reader.

`engineState` is the saved session engine as bytes. A Firestore document cannot be larger than 1 MB; FS-07 measures a real one and fails loudly if it is ever close.

### 5.2a Reader profiles (groundwork for a later social feature)

Peter asked for profiles on 2026-11-30 so a social feature can be added later, and confirmed this design the same day: these five fields, no photo, sharing progress off to start, and a profile readable only by its owner until the social feature exists. This PRD builds the profile itself and nothing social: no friends, no feed, no search, no way to see another reader yet.

- **The profile is a separate top-level collection, `profiles`, not part of `users/{uid}`.** Everything under `users/{uid}` is private to that reader. A profile is what other signed-in readers will be allowed to see once the social feature exists. Until then only its owner can read it. Keeping the two apart means the social feature opens profiles with one rule change and never needs a rule that opens private data.
- **Fields:**
  - `displayName` (String): asked for when the account is created, editable in Settings. 1 to 30 characters. Two readers may share a name.
  - `joinedAt` (Date): set once, when the profile is created.
  - `showsProgress` (Bool, starts false): the reader's choice to share the two numbers below.
  - `streakCount` (Int) and `articlesFinished` (Int): copies of numbers the app already works out, written to the profile when a session finishes, and only while `showsProgress` is true. When it is false they are saved as 0.
- **Never on a profile:** the email address, the session intention text, quiz answers, bookmarks.
- **No photo.** A photo needs Cloud Storage, which needs the Blaze plan. The profile shows the reader's initial in a `Theme` shape instead. Adding `imageURL` later is one optional property.
- **The struct** is `Profile` in `SummaKit/Store/Records.swift`, Codable, every property a `var` with a starting value, like the other records. New properties added later for the social feature must be optional, because every saved profile has to keep matching the struct.
- **The store** gains two functions on `UserStoring`: `profile()` and `saveProfile(_:)`. `LocalUserStore` keeps the profile in its JSON file so the UI tests cover the screens.

### 5.3 How the store is written

- Every network call is `try await` inside `do / catch`, and every catch prints `😡 ERROR: ` with what failed.
- Saving follows the course shape: `let data = try Firestore.Encoder().encode(record)` then `try await document.setData(data)`. Never `setData(from:)` or `addDocument(from:)`.
- Deleting follows the course shape: `try await document.delete()`.
- Reading uses `getDocuments()` on each collection, once, at sign-in. `@FirestoreQuery` is not used: it only works inside a view, and Summa's data is read by `AppModel`.

### 5.4 Security Rules (Peter pastes this into the Firestore Rules tab)

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userID} {
      allow read, write: if request.auth != null && request.auth.uid == userID;
    }
    match /users/{userID}/{collection}/{document} {
      allow read, write: if request.auth != null && request.auth.uid == userID;
    }
    match /profiles/{userID} {
      allow read, delete: if request.auth != null && request.auth.uid == userID;
      allow create, update: if request.auth != null
        && request.auth.uid == userID
        && request.resource.data.keys().hasOnly(
             ['displayName', 'joinedAt', 'showsProgress', 'streakCount', 'articlesFinished'])
        && request.resource.data.displayName is string
        && request.resource.data.displayName.size() >= 1
        && request.resource.data.displayName.size() <= 30;
    }
  }
}
```

This is stricter than the course base rule. For private data, signed in is not enough; the reader's id must match the id in the path. For now a profile can be read and changed only by its owner (Peter's choice, 2026-11-30); the social feature's own PRD will open reading to other signed-in readers. The rule already refuses any field that is not on the list, so nobody can slip an email address or anything else into a document that will one day be public. FS-10 tested this exact text on the emulator on 2026-12-03 (`firestore.rules` is a copy of it): all 6 rules tests passed. What that does not prove is that the rules published in the console are this same text; compare them by eye in the Rules tab.

### 5.5 Launch arguments

| Argument | After this PRD |
|---|---|
| `-localStore YES` (new) | Skip sign-in and use `LocalUserStore`. Every UI test passes this. Only compiled into debug builds. |
| `-firebaseEmulator YES` (new, added in FS-06) | Firebase calls go to the Local Emulator on the Mac, never the real project. Only compiled into debug builds. |
| `-resetStore YES` | Deletes the local store's JSON file. Has no effect on Firestore. With the emulator it also signs out at launch. |
| `-inMemoryStore YES` | Local store keeps nothing between launches. |
| `-clockSpeed`, `-summaNow`, `-skipSignup` | Unchanged. |

## 6. What only Peter can do (FS-00, before any Firebase code)

Nothing in Phase 2 can be tested until these are done. Phase 1 does not need them.

1. **Pick the real Bundle Identifier.** Done 2026-12-02: Peter kept `com.summaapp.ios` and registered it in Firebase project `summaapp-b3f3e`. Firebase registers an app by its exact bundle id, so changing it later means registering again.
2. Firebase console: create a project named Summa.
3. Add an iOS app with that Bundle Identifier. Download `GoogleService-Info.plist` and put it in `~/summa/Summa/`. Do not paste its contents into chat.
4. Build ▸ Authentication ▸ Sign-in method: turn on Email/Password.
5. Build ▸ Firestore Database ▸ Create database. Choose production mode (never test mode) and a region near you.
6. Firestore ▸ Rules tab: paste the text from 5.4 and publish.

Cloud Storage and the Blaze plan are not needed; Summa stores no files.

## 7. Tickets

Rules for every ticket: one commit starting with the ticket id; `xcodegen generate` after adding or moving a file; unit tests and the touched UI test classes must pass; the full UI suite runs at each gate; one `xcodebuild` at a time; Fable plans and checks, a Sonnet executor does the work.

### Phase 1: Get ready, with no Firebase and no change the reader can see

**FS-01 The list of store functions, and plain records**
In SummaKit: add `UserStoring`, a protocol listing every function `AppModel` calls on the store today, each marked `async throws`. Add five Codable structs next to the existing `@Model` classes: `ReaderSettings`, `SessionEntry`, `LessonCompletion`, `QuizAnswer`, `Bookmark`, each property a `var` with the same starting value as today. Also add the `Profile` struct and the two profile functions from 5.2a, so the protocol is whole from the start. Nothing uses them yet.

**FS-02 `LocalUserStore`**
In SummaKit: a class that keeps the five kinds of record in arrays plus the profile, follows `UserStoring`, and saves them as one JSON file in Application Support (or nowhere, when `inMemory` is true). Copy the 7 store tests (5 in `UserStoreTests`, 1 in `ProgressTests`, 1 in `BookTests`) to run against it, and add tests for the profile and for reading the JSON file back.
Check: `swift test` passes with both old and new store tests.

**FS-03 `AppModel` reads once and writes behind**
The risky one. `AppModel` holds `any UserStoring`. A new `func load() async` reads everything once. Each of the 25 store calls becomes: change the value in `AppModel` first, then `Task { do { try await store.… } catch { print("😡 ERROR: …") } }`. `AppModel.live()` builds a `LocalUserStore`. `SummaApp` shows a `ProgressView` until `load()` finishes.
Check: full UI suite, with attention to the tests that relaunch mid-session and the 3 AM rollover tests.

**FS-04 Remove SwiftData**
Delete the old `UserStore`, the five `@Model` classes and the old copies of the store tests.
Check: `grep -rn SwiftData Summa SummaKit` prints nothing; `swift test`; **Gate 1: full UI suite.**

### Phase 2: Firebase (needs FS-00 done)

**FS-05 Add Firebase to the project**
`project.yml`: add the firebase-ios-sdk package with `FirebaseAuth` and `FirebaseFirestore`. Add `GoogleService-Info.plist` to `.gitignore`. `SummaApp`: `import FirebaseCore` and `FirebaseApp.configure()` in `init()`, skipped when `-localStore YES` is passed.
Check: the app builds and launches; the console shows no Firebase configuration error.

**FS-06 Front door and LoginView**
`ContentView` as AGENTS.md describes: `signedIn` and `authChecked` in `@State`, a `Group` showing `ProgressView()`, then `RootView` or `LoginView`, driven by `for await user in Auth.auth().authStateChanges`. `LoginView`: email and password fields, Sign In and Create Account buttons, an `.alert` when either fails. Built from `Summa/Theme` parts. Add Sign Out to `SettingsView` (`try Auth.auth().signOut()` in `do / catch`).
There is no drawn design for this screen. It ships looking like the rest of the app and is flagged for Peter's review.
Check: new UI test file for the alert on a bad password is not possible without a network, so this ticket is checked by hand on the Simulator: create account, sign out, sign in, wrong password shows the alert.

**FS-07 `FirestoreUserStore`**
In the app target: a class that follows `UserStoring` using the layout in 5.2 and the shapes in 5.3. It takes the reader's uid when created. Measures `engineState` and prints `😡 ERROR:` if it passes 500,000 bytes.

**FS-08 Wire it together**
When `ContentView` sees a signed-in reader it creates a new `AppModel` with `FirestoreUserStore(uid:)` and calls `load()`. Signing out throws that `AppModel` away, so a second reader on the same phone never sees the first one's data. A new account with no `startDate` goes to the existing Welcome and Pace screens.
Check by hand: two accounts on one Simulator see separate progress.

**FS-08a Reader profile**
`Profile` and the two store functions (5.2a) are already in SummaKit and `LocalUserStore` from FS-01 and FS-02; add them to `FirestoreUserStore`. After a new account is created, one new screen asks for a display name before Welcome; Continue is disabled while the name is empty. Settings gains a Profile row that opens `ProfileView`: the initial, the display name (editable, with Cancel and Save in the toolbar), "Joined" with the date, and a "Share my streak and progress" switch. When a session finishes and the switch is on, the two counts are saved to the profile.
There is no drawn design for these two screens. They ship built from `Summa/Theme` parts and are flagged for Peter's review.
Check: UI tests on the local store for naming at sign-up, editing the name, Cancel leaving it unchanged, and the switch. By hand on Firestore: the `profiles` document appears, and holds 0 for both counts while the switch is off.

**FS-09 Delete account**
Settings ▸ Delete Account, with a confirming alert. Deletes the `profiles/{uid}` document and every document under `users/{uid}`, then the Authentication account. If Firebase answers that the reader must sign in again first, show that in an alert.

**FS-10 Emulator tests**
A new unit test target `SummaTests` (Swift Testing) that runs `FirestoreUserStore` against the Firebase Local Emulator: save and read back each record, bookmark toggle, session per day, the profile, and rules tests: reader A cannot read reader B's private data; reader A can neither read nor change reader B's profile; a profile with an extra field or a 31-character name is refused. Needs `firebase-tools` and Java on the Mac; the ticket lists the install commands and stops for Peter's yes before installing anything.

**FS-11 Documents and hand test**
Update `CLAUDE.md` (the "No server, no sign-in" rule, the launch arguments, where `GoogleService-Info.plist` goes on a fresh clone), the Signup section of the concept doc, `docs/agents-exceptions.md` and the decisions log. Then run this by hand on the Simulator and record the result:
1. Create an account. Finish a session. Bookmark an article.
2. Check the Firebase console shows the documents under your uid.
3. Turn off the Mac's Wi-Fi. Do another day's session with `-summaNow`. Quit and relaunch: the session and streak are still there.
4. Turn Wi-Fi on. The console shows the new documents.
5. Delete the app, reinstall, sign in: progress, streak and bookmarks are back.
6. Delete Account: the console shows nothing under that uid and the account is gone from Authentication.

**Hand test result (Peter, live project `summaapp-b3f3e`, 2026-12-04, iPhone 18 Pro Max simulator, build `f88b03a`):**

Before the app could work, three things had to be set up in the Firebase console, all by Peter: Email/Password sign-in, the Firestore database (created as `(default)` in production mode), and the Security Rules (the text of `firestore.rules`, pasted and published). Until the database existed the app showed its "Could not load your reading" screen; Firestore's own reason was "Permission denied on the service".

- Step 1, passed: Create Account, the display name, a finished session and a bookmark all worked.
- Step 2, passed: the console shows `profiles/{uid}` with exactly five fields, `showsProgress` false and both counts 0; `users/{uid}` with the six settings fields; `sessions/2026-12-03` with `isDone` true after the session was finished; and documents in `answers` and `completions`. The bookmark (`bookmarks/I-II.3.2`) is confirmed in the app's own Firestore cache as accepted by the server; Peter has not yet looked at it in the console.
- Steps 3 and 4 (working offline, then syncing), **not run**: Peter chose to skip them on 2026-12-04. Working with no connection has therefore never been tested, on the emulator or on the live project. It should be run before the app goes to real readers.
- Step 5, passed with one difference: Claude deleted the app from the simulator (its data folder was confirmed gone) and installed it fresh. It opened with the reading restored from the server: Articles I and II finished, "Done today", a 1-day streak. It did not ask for a sign-in, because iOS keeps the sign-in in its keychain when an app is deleted. So getting progress back is proven; typing the password again on a fresh install was not needed and so not tested.
- Step 6, passed on the app's side, in two parts. First try: the sign-in was about 50 minutes old, so the reading was erased, Firebase refused to delete the account ("requires recent authentication"), and the app showed its alert saying so. This is the path the emulator tests could not reach. Second try: Peter signed out, signed in, set the app up again (name, Welcome, pace), tapped Delete Account, and the app returned to the sign-in screen with no error printed. Not yet checked by Peter in the console: that `users` and `profiles` hold nothing under his id and that Authentication no longer lists his email.

A weakness found in step 6: after the "fresh sign-in needed" alert the reader's profile and settings are already erased, so signing in again sends them through the name, Welcome and pace screens before they can reach Delete Account a second time. Asking for the password in that alert and finishing the deletion there would be better. Not changed.

Two things to know when checking the console: its list of sub-collections under a document does not always show every one (it listed `answers` and `completions` but not `sessions`, though a direct link to `sessions/2026-12-03` opened the document); and a session read before 3 AM is saved under the day before, as designed.

**Gate 2: unit tests, emulator tests, full UI suite. Then the PR.**

**Gate 2 result, 2026-12-03:** SummaKit 85 passed; emulator unit tests 15 passed; UI suite 29 tests, 27 passed, 1 skipped, 1 failed, with no sleep during the run. The one failure was a timing fault in the delete-account test around iOS's "Save Password?" prompt. The test was fixed.

**Gate 2 passed, 2026-12-03 (12:56 to 13:14), at commit `9dea78a`:** one clean full run with no sleep. SummaKit 85 passed; emulator unit tests 15 passed; UI suite 29 tests, 28 passed, 0 failed, 1 skipped (LargeTextScreenshots). What is left before the PR is Peter's hand test on the live project.

## 8. New exceptions to AGENTS.md (FS-11 adds them to `docs/agents-exceptions.md`)

| Rule | What Summa does | Why |
|---|---|---|
| No manager, service or store class on Firebase screens | One `FirestoreUserStore` used by `AppModel` | Decision 3. |
| `@FirestoreQuery` in `ListView` | `getDocuments()` once at sign-in | The data is read by `AppModel`, not by a view. |
| Model has `@DocumentID var id: String?` | No `@DocumentID` | Records live in SummaKit, which has no Firebase. |
| Base rule `if request.auth != null` | Rule also checks the uid | Each reader's data is private. |
| Learned list | A protocol with `async throws` functions, `any UserStoring`, subcollections, `getDocuments()` | One sentence each in the exceptions file. |

## 9. Risks and things to know

- **Cost of reading at sign-in.** Every launch reads every completion and answer document. For the 40-article treatise that is a few hundred reads. For the whole Summa (about 3,000 articles) it would be thousands per launch. The fix, if it comes to that, is one summary document per reader. Not in this PRD.
- **Free-tier limits.** As I recall, Firestore's free plan allows about 50,000 document reads and 20,000 writes a day. Check the Firebase pricing page; I have not verified the current numbers.
- **Writes per session.** The session engine is saved after every step, so one session is roughly 30 to 60 writes.
- **Personal text in the cloud.** The reader's intention for each session is free text they wrote, and it will now sit on Google's servers with their email. Before the App Store, Summa needs a privacy policy and the matching privacy labels.
- **Profiles are private to their owner for now.** When the social feature opens them to other signed-in readers, anyone with an account and some skill could list display names. That is why the profile holds so little and sharing progress starts off.
- **Display names are not checked for rude words or impersonation.** That and reporting or blocking belong to the social feature's own PRD, and Apple will expect them once readers can see each other.
- **Fresh clones do not build** until `GoogleService-Info.plist` is copied in, because it is not committed.
- **A key inside the plist is not a secret,** but the file stays out of Git per AGENTS.md.
- **FS-03 changes timing.** Today a save finishes before the next line runs. After FS-03 it finishes a moment later. A reader who quits the app in that moment could lose the last step. `LocalUserStore` writes fast enough that tests will not show it; FS-11 step 3 is the real check.
- **Screen Time lock work (SUM-11 to 14) is untouched,** but `lockOn` moves to Firestore with the other settings.
