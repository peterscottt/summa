import SwiftUI

/// The whole Summa as a cathedral wall: one window per treatise, Part I at the
/// bottom. Only the Treatise on Happiness has lessons in v1.
struct MapWallView: View {
    @Environment(AppModel.self) private var model
    @State private var settingsIsPresented = false

    var body: some View {
        let progress = model.treatiseProgress
        VStack(spacing: 0) {
            TilePatternView(color: Theme.green, tile: 22).frame(height: 22).clipped()
            ZStack(alignment: .topTrailing) {
                Text("Summa Theologiae")
                    .font(Theme.display(30))
                    .dynamicTypeSize(...DynamicTypeSize.large)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 14)
                    .accessibilityAddTraits(.isHeader)
                Button {
                    settingsIsPresented = true
                } label: {
                    Image(systemName: "person.circle").resizable().scaledToFit().foregroundStyle(Theme.green)
                        .frame(width: 26, height: 26)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("settingsButton")
                .accessibilityLabel("Settings")
                .padding(.trailing, 12)
                .padding(.top, 8)
            }
            VStack(spacing: 6) {
                HStack {
                    Text("\(Int((progress * 100).rounded()))% of this treatise read")
                    Spacer()
                }
                .font(Theme.serif(13, weight: .semibold))
                .accessibilityIdentifier("mapProgress")
                ZStack(alignment: .leading) {
                    // Stretch the green from the left edge to the part that is read.
                    Theme.green.scaleEffect(x: progress, anchor: .leading)
                    Rectangle().strokeBorder(Theme.green, lineWidth: 1.5)
                }
                .frame(height: 12)
                .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.pagePadding)
            .padding(.top, 12)

            CathedralWallView(currentIsDone: progress >= 1)
                .aspectRatio(342.0 / 470.0, contentMode: .fit)
                .padding(.horizontal, Theme.pagePadding)
                .padding(.top, 10)
                .layoutPriority(-1)

            HStack(alignment: .bottom, spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(progress >= 1 ? "Read" : "Now reading").summaLabel(tracking: 1.7)
                    Text(model.treatise?.title ?? "").font(Theme.display(22))
                    if let treatise = model.treatise {
                        Text("Questions \(treatise.firstQuestion) to \(treatise.lastQuestion)")
                            .font(Theme.serif(13))
                    }
                }
                Spacer()
                Button {
                    model.mapScreen = .treatise
                } label: {
                    Text("Open")
                        .font(Theme.display(20))
                        .dynamicTypeSize(...DynamicTypeSize.large)
                        .foregroundStyle(Theme.eggshell)
                        .padding(.top, 10)
                        .frame(width: 96, height: 52)
                        .background(
                            UnevenRoundedRectangle(
                                topLeadingRadius: 48, bottomLeadingRadius: 2,
                                bottomTrailingRadius: 2, topTrailingRadius: 48
                            )
                            .fill(Theme.green)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("openTreatise")
            }
            .padding(.horizontal, Theme.pagePadding)
            .padding(.top, 8)
            .padding(.bottom, 10)
            Spacer(minLength: 0)
        }
        .foregroundStyle(Theme.text)
        .background(Theme.eggshell.ignoresSafeArea())
        .sheet(isPresented: $settingsIsPresented) {
            NavigationStack {
                SettingsView()
            }
        }
    }
}
