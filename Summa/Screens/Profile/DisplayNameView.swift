import SwiftUI

/// Shown once, before Welcome, to a new reader. Asks what to call them.
struct DisplayNameView: View {
    @Environment(AppModel.self) private var model
    /// What the reader has typed so far.
    @State private var name = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("What should we call you?")
                    .font(Theme.display(40))
                    .padding(.top, 40)
                    .accessibilityAddTraits(.isHeader)
                Text("Other readers may see this name one day. You can change it in Settings.")
                    .font(Theme.serif(17))
                    .foregroundStyle(Theme.quiet)
                    .padding(.top, 8)

                SectionLabelView(title: "Display name").padding(.top, 28)
                TextField("Your name", text: $name)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .submitLabel(.done)
                    .font(Theme.serif(17))
                    .frame(minHeight: 50)
                    .accessibilityIdentifier("nameField")
                    // Cuts the text back when it grows past the limit.
                    .onChange(of: name) { _, newValue in
                        if newValue.count > AppModel.displayNameLimit {
                            name = String(newValue.prefix(AppModel.displayNameLimit))
                        }
                    }
                SettingsDividerView()

                Button("Continue") {
                    model.saveProfile(displayName: name, showsProgress: false)
                }
                .buttonStyle(.glassProminent)
                .buttonSizing(.flexible)
                .controlSize(.large)
                .font(Theme.display(22))
                .tint(Theme.green)
                .foregroundStyle(Theme.eggshell)
                .disabled(AppModel.cleanDisplayName(name).isEmpty)
                .accessibilityIdentifier("nameContinue")
                .padding(.top, 28)
            }
            .padding(.horizontal, Theme.pagePadding)
            .padding(.bottom, 30)
        }
        .foregroundStyle(Theme.text)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.eggshell.ignoresSafeArea())
    }
}
