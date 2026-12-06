import SummaKit
import SwiftUI

/// The first screen each day: the question, its rose window, and Begin.
struct TodayView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        // GeometryReader is needed here: the tile frame is fitted to the screen's size and safe areas, which only the proxy knows.
        GeometryReader { proxy in
            // The clearing is a whole number of tiles wide and tall, and its edges
            // run through tile centres, so the pattern meets it cleanly on every side.
            let tile: CGFloat = 44
            let full = CGSize(
                width: proxy.size.width,
                height: proxy.size.height + proxy.safeAreaInsets.top + proxy.safeAreaInsets.bottom
            )
            let frameWidth = ((full.width - 32) / tile).rounded(.down) * tile
            let left = (full.width - frameWidth) / 2
            let top = left
            let contentTop = max(46, proxy.safeAreaInsets.top - top + 34)
            let barHeight = 60 + proxy.safeAreaInsets.bottom
            let frameHeight = ((full.height - top - barHeight - 10) / tile).rounded(.down) * tile
            ZStack(alignment: .topLeading) {
                Theme.green
                TilePatternView(tile: tile, phase: CGPoint(x: left - tile / 2, y: top - tile / 2))
                    .opacity(0.3)
                SteppedFrame()
                    .fill(Theme.green)
                    .frame(width: frameWidth, height: frameHeight)
                    .offset(x: left, y: top)
                TodayContentView()
                    .padding(.horizontal, 28)
                    .padding(.top, contentTop)
                    .padding(.bottom, 30)
                    .frame(width: frameWidth, height: frameHeight)
                    .offset(x: left, y: top)
                Button {
                    model.mapScreen = .treatise
                } label: {
                    HStack(spacing: 7) {
                        Image(systemName: "chevron.left").resizable().scaledToFit().accessibilityHidden(true).frame(width: 6, height: 11)
                        Text("Map").font(Theme.serif(14, weight: .semibold))
                    }
                    .frame(height: 36)
                    .padding(.horizontal, 6)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("todayBack")
                .accessibilityLabel("Back to the treatise")
                .offset(x: left + tile + 2, y: top + 1 + (contentTop - 46))
                SummaTabBarView(dark: true)
                    .frame(width: full.width, height: 60)
                    .offset(y: full.height - barHeight)
            }
            .frame(width: full.width, height: full.height, alignment: .topLeading)
            .ignoresSafeArea()
        }
        .foregroundStyle(Theme.eggshell)
    }
}
