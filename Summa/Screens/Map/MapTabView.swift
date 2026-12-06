import SwiftUI

struct MapTabView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        switch model.mapScreen {
        case .wall: MapWallView()
        case .treatise: TreatiseView()
        case .today: TodayView()
        }
    }
}
