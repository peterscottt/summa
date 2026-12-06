import Foundation

/// Where the reader is inside the Map tab. Today's question screen sits on top
/// at launch, with the treatise and the cathedral wall one tap back each.
enum MapScreen {
    case wall, treatise, today
}
