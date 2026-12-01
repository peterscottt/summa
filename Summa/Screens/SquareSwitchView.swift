import SwiftUI

/// The square on-off switch from the designs.
struct SquareSwitchView: View {
    let isOn: Bool

    var body: some View {
        ZStack(alignment: isOn ? .trailing : .leading) {
            Rectangle().fill(isOn ? Theme.green : Color.clear)
            Rectangle().strokeBorder(Theme.green, lineWidth: 1.5)
            Rectangle()
                .fill(isOn ? Theme.eggshell : Theme.green)
                .frame(width: 20, height: 20)
                .padding(4)
        }
        .frame(width: 50, height: 28)
        .animation(.easeOut(duration: 0.12), value: isOn)
    }
}
