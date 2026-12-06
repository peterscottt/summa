import SwiftUI

/// Edits the reader's profile. The screen edits its own copy, so Cancel needs no extra code.
struct ProfileView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    // Not private: SettingsView passes it in. A struct is copied, so this screen edits its own copy.
    @State var profile: Profile

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // A green outlined square holding the first letter of the name. An empty name shows a question mark.
                let letter = profile.displayName.first.map { String($0).uppercased() } ?? "?"
                Text(letter)
                    .font(Theme.display(40))
                    .foregroundStyle(Theme.green)
                    .frame(width: 72, height: 72)
                    .background(Theme.eggshell)
                    .overlay(Rectangle().stroke(Theme.green, lineWidth: 2))
                    .accessibilityHidden(true)
                    .padding(.top, 16)

                SectionLabelView(title: "Display name").padding(.top, 28)
                TextField("Your name", text: $profile.displayName)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .submitLabel(.done)
                    .font(Theme.serif(17))
                    .frame(minHeight: 50)
                    .accessibilityIdentifier("profileName")
                    // Cuts the text back when it grows past the limit.
                    .onChange(of: profile.displayName) { _, newValue in
                        if newValue.count > AppModel.displayNameLimit {
                            profile.displayName = String(newValue.prefix(AppModel.displayNameLimit))
                        }
                    }
                SettingsDividerView()
                // How much of the allowed name length is used so far.
                Text("\(profile.displayName.count) of \(AppModel.displayNameLimit)")
                    .font(Theme.serif(13))
                    .foregroundStyle(Theme.quiet)
                    .padding(.top, 6)
                // A profile that has not been saved yet has no join date, so it says Today.
                SettingsRowView(
                    title: "Joined",
                    value: profile.joinedAt == Date.distantPast
                        ? "Today" : profile.joinedAt.formatted(date: .abbreviated, time: .omitted),
                    chevron: false
                )

                SectionLabelView(title: "Sharing").padding(.top, 16)
                Toggle("Share my streak and progress", isOn: $profile.showsProgress)
                    .font(Theme.serif(17))
                    .tint(Theme.green)
                    .frame(minHeight: 50)
                    .accessibilityIdentifier("profileShare")
                Text("When this is on, your streak and the number of articles you have finished are saved to your profile.")
                    .font(Theme.serif(14))
                    .foregroundStyle(Theme.quiet)
                    .padding(.top, 6)
            }
            .padding(.horizontal, Theme.pagePadding)
            .padding(.bottom, 30)
        }
        .foregroundStyle(Theme.text)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.eggshell.ignoresSafeArea())
        .navigationBarBackButtonHidden()
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel", role: .cancel) {
                    dismiss()
                }
                .accessibilityIdentifier("profileCancel")
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    saveData()
                }
                .disabled(AppModel.cleanDisplayName(profile.displayName).isEmpty)
                .accessibilityIdentifier("profileSave")
            }
        }
        .tint(Theme.green)
    }

    /// Saves the edited copy into the app, then closes the screen.
    func saveData() {
        model.saveProfile(displayName: profile.displayName, showsProgress: profile.showsProgress)
        dismiss()
    }
}
