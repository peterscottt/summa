import FirebaseAuth
import FirebaseCore
import FirebaseFirestore
import SwiftUI

@main
struct SummaApp: App {
    @State private var model: AppModel?
    @State private var failure: String?

    init() {
        // Firebase must be set up before any other Firebase call. The UI tests pass
        // `-localStore YES`, which keeps the app off Firebase completely.
        if !LaunchArgument.usesLocalStore {
            FirebaseApp.configure()
            if LaunchArgument.usesFirebaseEmulator {
                // Testing only: talk to the emulator on this Mac, never the real project.
                Auth.auth().useEmulator(withHost: "127.0.0.1", port: 9099)
                // The emulator's database, not the real one.
                Firestore.firestore().useEmulator(withHost: "127.0.0.1", port: 8080)
            }
        }
        do {
            _model = State(initialValue: try AppModel.live())
        } catch {
            print("😡 ERROR: Summa could not start. \(error)")
            _failure = State(initialValue: "\(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            if let model {
                Group {
                    if model.isLoaded {
                        ContentView()
                    } else {
                        // Shown for a moment while the saved data is read.
                        ProgressView()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(Theme.eggshell)
                    }
                }
                .environment(model)
                .task {
                    await model.load()
                }
            } else {
                // Only reachable if the bundled content or the data store is broken.
                VStack(spacing: 12) {
                    Text("Summa could not start")
                        .font(Theme.display(28))
                    Text(failure ?? "Unknown error")
                        .font(Theme.serif(15))
                        .multilineTextAlignment(.center)
                }
                .foregroundStyle(Theme.text)
                .padding(Theme.pagePadding)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Theme.eggshell)
            }
        }
    }
}
