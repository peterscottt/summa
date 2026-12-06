import FirebaseAuth
import FirebaseCore
import FirebaseFirestore
import SwiftUI

@main
struct SummaApp: App {
    init() {
        // Firebase must be set up before any other Firebase call. The UI tests pass
        // `-localStore YES`, which keeps the app off Firebase completely.
        if !LaunchArgument.usesLocalStore {
            FirebaseApp.configure()
            if LaunchArgument.usesFirebaseEmulator {
                // Testing only: talk to the emulator on this Mac, never the real project.
                Auth.auth().useEmulator(withHost: "127.0.0.1", port: 9099)
                // The emulator's database, not the real one. The emulator does not
                // speak the secure (SSL) connection the real database needs, so it
                // is turned off here, and nothing is kept on the phone between runs.
                let settings = Firestore.firestore().settings
                settings.host = "127.0.0.1:8080"
                settings.isSSLEnabled = false
                settings.cacheSettings = MemoryCacheSettings()
                Firestore.firestore().settings = settings
                // Tests that pass -resetStore YES start signed out.
                if UserDefaults.standard.bool(forKey: LaunchArgument.resetStore.rawValue) {
                    do {
                        try Auth.auth().signOut()
                    } catch {
                        print("😡 ERROR: Could not sign out at launch. \(error.localizedDescription)")
                    }
                }
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
