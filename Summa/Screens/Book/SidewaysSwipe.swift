import SwiftUI

extension View {
    /// A clear, mostly horizontal drag. Runs alongside scrolling and taps.
    func sidewaysSwipe(
        left: @escaping () -> Void, right: @escaping () -> Void, isSwiping: Binding<Bool>? = nil
    ) -> some View {
        return simultaneousGesture(
            DragGesture(minimumDistance: 30)
                .onChanged { drag in
                    guard let isSwiping else { return }
                    let sideways = abs(drag.translation.width) > 30
                        && abs(drag.translation.width) > 2 * abs(drag.translation.height)
                    if sideways != isSwiping.wrappedValue { isSwiping.wrappedValue = sideways }
                }
                .onEnded { drag in
                    let width = drag.translation.width
                    let height = drag.translation.height
                    if let isSwiping {
                        if abs(width) > 30, abs(width) > 2 * abs(height) { isSwiping.wrappedValue = true }
                        Task {
                            do {
                                try await Task.sleep(for: .seconds(0.3))
                            } catch {
                                print("😡 ERROR: The wait after a swipe was interrupted. \(error.localizedDescription)")
                            }
                            isSwiping.wrappedValue = false
                        }
                    }
                    guard abs(width) > 60, abs(width) > 2 * abs(height) else { return }
                    if width < 0 { left() } else { right() }
                }
        )
    }
}
