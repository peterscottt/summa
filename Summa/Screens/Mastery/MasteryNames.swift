import Foundation
import SummaKit

extension MasteryLevel {
    var name: String {
        switch self {
        case .locked: return "Locked"
        case .met: return "Met"
        case .learning: return "Learning"
        case .mastered: return "Mastered"
        }
    }
}

extension String {
    var capitalizedFirst: String {
        return prefix(1).uppercased() + dropFirst()
    }
}
