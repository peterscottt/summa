import SwiftUI

/// Drag one slider to pick minutes a day. Used at signup and from Settings.
struct PaceView: View {
    @Environment(AppModel.self) private var model
    let title: String
    let buttonTitle: String
    let initialMinutes: Int
    let onBack: () -> Void
    let onDone: (Int) -> Void

    @State private var minutes = 15.0

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .resizable()
                        .scaledToFit()
                        .foregroundStyle(Theme.green)
                        .frame(width: 7, height: 12)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Back")
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.top, 6)
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(Theme.display(44))
                    .padding(.top, 20)
                    .accessibilityAddTraits(.isHeader)
                VStack(spacing: 2) {
                    Text("\(Int(minutes))")
                        .font(Theme.display(112))
                        .foregroundStyle(Theme.green)
                        .contentTransition(.numericText())
                        .accessibilityIdentifier("paceMinutes")
                    Text("minutes a day").font(Theme.serif(18))
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 28)
                .accessibilityElement(children: .combine)
                MinutesBarView(minutes: $minutes, range: 5...60)
                    .padding(.top, 22)
                SectionLabelView(title: "Time to finish").padding(.top, 28)
                Text(model.finishEstimate(minutesPerDay: Int(minutes)))
                    .font(Theme.display(38))
                    .frame(maxWidth: .infinity)
                    .padding(.top, 16)
                    .accessibilityIdentifier("finishEstimate")
            }
            .padding(.horizontal, Theme.pagePadding)
            Spacer(minLength: 12)
            Text("You set your minutes again each day.")
                .font(Theme.serif(14))
                .foregroundStyle(Theme.quiet)
                .padding(.bottom, 14)
            Button {
                onDone(Int(minutes))
            } label: {
                ArrowLabelView(title: buttonTitle)
            }
            .buttonStyle(.glassProminent)
            .buttonSizing(.flexible)
            .controlSize(.large)
            .font(Theme.display(22))
            .tint(Theme.green)
            .foregroundStyle(Theme.eggshell)
            .accessibilityIdentifier("paceDone")
            .padding(.horizontal, Theme.pagePadding)
            .padding(.bottom, 14)
        }
        .foregroundStyle(Theme.text)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.eggshell.ignoresSafeArea())
        .animation(.snappy(duration: 0.15), value: minutes)
        .onAppear { minutes = Double(initialMinutes) }
    }
}
