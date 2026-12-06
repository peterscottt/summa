import FirebaseAuth
import SwiftUI

/// The app's front door. It shows a spinner until Firebase says whether someone
/// is signed in, then the sign-in screen, or the app itself once the signed-in
/// reader's own data has been opened.
struct ContentView: View {
    @State private var signedIn = false
    @State private var authChecked = false
    /// The app's data for the signed-in reader. Nil when nobody is signed in.
    @State private var model: AppModel?
    @State private var startFailure: String?
    /// The reader whose data `model` holds.
    @State private var loadedUserID: String?

    var body: some View {
        Group {
            if let startFailure {
                StartFailedView(title: "Summa could not start", message: startFailure, retry: nil)
            } else if !authChecked {
                LoadingView()
            } else if !signedIn {
                LoginView()
            } else if let model, model.isLoaded {
                if let loadError = model.loadError {
                    StartFailedView(title: "Could not load your reading", message: loadError) {
                        Task { await model.load() }
                    }
                } else {
                    RootView()
                        .environment(model)
                }
            } else {
                LoadingView()
            }
        }
        .task {
            // The UI tests run with no account and no Firebase at all.
            guard !LaunchArgument.usesLocalStore else {
                signedIn = true
                authChecked = true
                await openLocalApp()
                return
            }
            // A for loop that waits: Firebase sends a value now, and again each
            // time someone signs in or out.
            for await user in Auth.auth().authStateChanges {
                signedIn = (user != nil)
                authChecked = true
                if let user {
                    await openApp(for: user.uid)
                } else {
                    // Signed out: throw the reader's data away, so the next
                    // reader on this phone never sees it.
                    model = nil
                    loadedUserID = nil
                }
            }
        }
    }

    /// Opens the app on the saved file on this phone (testing only).
    func openLocalApp() async {
        do {
            let store = try AppModel.makeLocalStore()
            let newModel = try AppModel.live(store: store)
            model = newModel
            await newModel.load()
        } catch {
            print("😡 ERROR: Summa could not start. \(error)")
            startFailure = "\(error)"
        }
    }

    /// Opens the app on this reader's data in Firestore.
    func openApp(for userID: String) async {
        // Firebase can report the same reader twice.
        guard userID != loadedUserID else { return }
        loadedUserID = userID
        do {
            let store = FirestoreUserStore(uid: userID)
            let newModel = try AppModel.live(store: store)
            model = newModel
            await newModel.load()
        } catch {
            print("😡 ERROR: Summa could not start. \(error)")
            startFailure = "\(error)"
        }
    }
}
