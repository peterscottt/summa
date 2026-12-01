import SwiftUI

/// Label for a main button with the small arrow the designs use.
struct ArrowLabelView: View {
    let title: String

    var body: some View {
        HStack(spacing: 10) {
            Text(title)
            ArrowShape()
                .stroke(style: StrokeStyle(lineWidth: 1.8))
                .frame(width: 18, height: 14)
        }
    }
}
