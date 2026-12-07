import SwiftUI

/// Today's screen, with the lesson flow sliding over it.
struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        @Bindable var model = model
        ZStack {
            TabView(selection: $model.tab) {
                Tab("Map", systemImage: "map", value: AppTab.map) {
                    switch model.mapScreen {
                    case .wall: MapWallView()
                    case .treatise: TreatiseView()
                    case .today: TodayView()
                    }
                }
                Tab("Book", systemImage: "book", value: AppTab.book) {
                    BookTabView()
                }
                Tab("Mastery", systemImage: "diamond", value: AppTab.mastery) {
                    if let id = model.masteryConceptID, let concept = model.content.concept(id) {
                        ConceptView(concept: concept)
                            .id(id)
                    } else {
                        MasteryTreeView()
                    }
                }
            }
            // The lesson covers this screen completely, so VoiceOver must not reach under it.
            .accessibilityHidden(model.showingSession || model.showingSettings || model.needsSignup || model.needsName)
            if model.showingSettings {
                SettingsView()
                    .transition(.move(edge: .trailing))
                    .zIndex(2)
            }
            if model.needsSignup || model.needsName {
                SignupFlowView()
                    .transition(.opacity)
                    .zIndex(3)
            }
            if model.showingSession {
                SessionFlowView()
                    .transition(.move(edge: .bottom))
                    .zIndex(1)
            }
        }
        .animation(.easeInOut(duration: 0.28), value: model.showingSession)
        .animation(.easeInOut(duration: 0.25), value: model.showingSettings)
        .animation(.easeInOut(duration: 0.3), value: model.needsSignup)
        .animation(.easeInOut(duration: 0.3), value: model.needsName)
        .onChange(of: scenePhase, initial: true) { _, phase in
            if phase == .active {
                model.resume()
            } else {
                model.pause()
            }
        }
        .task {
            // The session clock. The model stops counting whenever the app is not in front.
            while !Task.isCancelled {
                do {
                    try await Task.sleep(for: .seconds(1))
                } catch {
                    print("😡 ERROR: The session clock's wait was interrupted. \(error.localizedDescription)")
                }
                model.tick()
            }
        }
    }
}
