import FirebaseAuth
import SwiftUI

/// The app's front door. It shows a spinner until Firebase says whether someone
/// is signed in, then the app itself or the sign-in screen.
struct ContentView: View {
    @State private var signedIn = false
    @State private var authChecked = false

    var body: some View {
        Group {
            if !authChecked {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Theme.eggshell)
            } else if signedIn {
                RootView()
            } else {
                LoginView()
            }
        }
        .task {
            // The UI tests run with no account and no Firebase at all.
            guard !LaunchArgument.usesLocalStore else {
                signedIn = true
                authChecked = true
                return
            }
            // A for loop that waits: Firebase sends a value now, and again each
            // time someone signs in or out.
            for await user in Auth.auth().authStateChanges {
                signedIn = (user != nil)
                authChecked = true
            }
        }
    }
}
