import SwiftUI

/// The one 3D element in the app: a filled, square-cornered button with a dark
/// edge under it. Disabled, it becomes a flat outline.
struct MainButtonStyle: ButtonStyle {
    enum Kind {
        /// Green face, for light screens.
        case green
        /// Eggshell face, for the dark green screens.
        case eggshell
    }

    var kind: Kind = .green

    func makeBody(configuration: Configuration) -> some View {
        MainButtonFaceView(kind: kind, configuration: configuration)
    }
}
