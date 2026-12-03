import SummaKit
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
                ProfileInitialView(name: profile.displayName)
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
                // A profile that has not been saved yet has no join date, so it says Today.
                SettingsRowView(
                    title: "Joined",
                    value: profile.joinedAt == Date.distantPast
                        ? "Today" : profile.joinedAt.formatted(date: .abbreviated, time: .omitted),
                    chevron: false
                )

                SectionLabelView(title: "Sharing").padding(.top, 16)
                Button {
                    profile.showsProgress.toggle()
                } label: {
                    HStack {
                        Text("Share my streak and progress").font(Theme.serif(17))
                        Spacer()
                        SquareSwitchView(isOn: profile.showsProgress)
                    }
                    .frame(minHeight: 50)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Share my streak and progress")
                .accessibilityValue(profile.showsProgress ? "On" : "Off")
                .accessibilityAddTraits(.isButton)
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
