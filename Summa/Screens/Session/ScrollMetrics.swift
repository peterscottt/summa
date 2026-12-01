import Foundation

/// How far a scroll view has been scrolled.
struct ScrollMetrics: Equatable {
    var offset: CGFloat = 0
    var viewport: CGFloat = 0
    var content: CGFloat = 0

    /// 0 to 1. Content that fits without scrolling counts as fully read.
    var progress: Double {
        guard content > 0, viewport > 0 else { return 0 }
        if content <= viewport + 1 { return 1 }
        return Double(min(1, max(0, (offset + viewport) / content)))
    }
}
