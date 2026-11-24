import SummaKit
import SwiftUI

struct RootView: View {
    var body: some View {
        VStack(spacing: 8) {
            Text("Summa")
                .font(.largeTitle)
            Text("Content format v\(SummaKit.contentFormatVersion)")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }
}
