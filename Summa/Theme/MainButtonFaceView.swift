import SwiftUI

/// What MainButtonStyle draws: the button's face, its dark edge, and the press.
struct MainButtonFaceView: View {
    let kind: MainButtonStyle.Kind
    let configuration: ButtonStyleConfiguration
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        let pressed = configuration.isPressed
        configuration.label
            .font(Theme.display(22))
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .foregroundStyle(isEnabled ? ink : outline)
            .background {
                if isEnabled {
                    RoundedRectangle(cornerRadius: 2).fill(face)
                } else {
                    Rectangle().strokeBorder(outline, lineWidth: 1.5)
                }
            }
            .offset(y: isEnabled && pressed ? 3 : 0)
            .background {
                if isEnabled {
                    RoundedRectangle(cornerRadius: 2).fill(edge).offset(y: 3)
                }
            }
            .padding(.bottom, 3)
            .contentShape(Rectangle())
            .animation(.easeOut(duration: 0.08), value: pressed)
    }

    private var face: Color {
        return kind == .green ? Theme.green : Theme.eggshell
    }
    private var ink: Color {
        return kind == .green ? Theme.eggshell : Theme.green
    }
    private var edge: Color {
        return kind == .green ? Theme.greenEdge : Theme.eggshellEdge
    }
    private var outline: Color {
        return kind == .green ? Theme.green : Theme.eggshell
    }
}
