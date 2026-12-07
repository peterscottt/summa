import FirebaseAuth
import SwiftUI

struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var editingPace = false
    @State private var editingProfile = false
    @State private var reminderOn = false
    @State private var reminderTime = Date()
    @State private var reminderNote: String?
    @State private var confirmingDelete = false
    @State private var deleteFailed = false
    @State private var deleteMessage = ""
    @State private var isDeleting = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Settings")
                        .font(Theme.display(40))
                        .accessibilityAddTraits(.isHeader)

                    SectionLabelView(title: "Profile").padding(.top, 22)
                    Button {
                        editingProfile = true
                    } label: {
                        SettingsRowView(title: "Display name", value: model.profile?.displayName ?? "Not set", chevron: true)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("settingsProfile")

                    SectionLabelView(title: "Reading").padding(.top, 16)
                    Button {
                        model.cycleTextSize()
                    } label: {
                        SettingsRowView(title: "Text size", value: model.textSizeName, chevron: true)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("settingsTextSize")
                    SettingsDividerView()
                    Button {
                        editingPace = true
                    } label: {
                        SettingsRowView(title: "Minutes a day", value: "\(model.minutesPerDay)", chevron: true)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("settingsPace")

                    SectionLabelView(title: "Reminder").padding(.top, 16)
                    Toggle("Daily reminder", isOn: $reminderOn)
                        .font(Theme.serif(17))
                        .tint(Theme.green)
                        .frame(minHeight: 50)
                        .accessibilityIdentifier("settingsReminder")
                        // Runs when the switch is flipped. It is skipped when the switch already
                        // matches what is saved, which is the case when the screen first loads the
                        // saved value and when setReminder turns the switch back off itself.
                        .onChange(of: reminderOn) {
                            if reminderOn != model.reminderOn {
                                setReminder(on: reminderOn)
                            }
                        }
                    if reminderOn {
                        SettingsDividerView()
                        DatePicker(selection: $reminderTime, displayedComponents: .hourAndMinute) {
                            Text("Time").font(Theme.serif(17))
                        }
                        .tint(Theme.green)
                        .frame(minHeight: 50)
                        .onChange(of: reminderTime) { _, _ in setReminder(on: true) }
                    }
                    if let reminderNote {
                        Text(reminderNote)
                            .font(Theme.serif(14))
                            .foregroundStyle(Theme.quiet)
                            .padding(.top, 6)
                    }

                    SectionLabelView(title: "App lock").padding(.top, 16)
                    SettingsRowView(title: "Locked apps", value: "Not available yet", chevron: false)

                    SectionLabelView(title: "About").padding(.top, 16)
                    SettingsRowView(title: "Translation", value: "English Dominican Province", chevron: false)
                    SettingsDividerView()
                    SettingsRowView(title: "Version", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "", chevron: false)

                    if !LaunchArgument.usesLocalStore {
                        SectionLabelView(title: "Account").padding(.top, 16)
                        SettingsRowView(title: "Signed in as", value: Auth.auth().currentUser?.email ?? "", chevron: false)
                        SettingsDividerView()
                        Button {
                            signOut()
                        } label: {
                            SettingsRowView(title: "Sign Out", value: "", chevron: false)
                        }
                        .buttonStyle(.plain)
                        .disabled(isDeleting)
                        .accessibilityIdentifier("settingsSignOut")
                        SettingsDividerView()
                        Button {
                            confirmingDelete = true
                        } label: {
                            SettingsRowView(title: "Delete Account", value: "", chevron: false)
                        }
                        .buttonStyle(.plain)
                        .disabled(isDeleting)
                        .accessibilityIdentifier("settingsDeleteAccount")
                    }
                }
                .padding(.horizontal, Theme.pagePadding)
                .padding(.top, 8)
                .padding(.bottom, 30)
            }
        }
        .foregroundStyle(Theme.text)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.eggshell.ignoresSafeArea())
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(role: .cancel) {
                    dismiss()
                }
                .accessibilityIdentifier("settingsClose")
            }
        }
        .sheet(isPresented: $editingPace) {
            PaceView(
                title: "How long each day?",
                buttonTitle: "Save",
                initialMinutes: model.minutesPerDay,
                onBack: { editingPace = false },
                onDone: { minutes in
                    model.setMinutesPerDay(minutes)
                    editingPace = false
                }
            )
        }
        .sheet(isPresented: $editingProfile) {
            NavigationStack {
                ProfileView(profile: model.profile ?? Profile())
            }
        }
        .onAppear {
            reminderOn = model.reminderOn
            reminderTime = model.reminderTime
        }
        .alert("Delete your account?", isPresented: $confirmingDelete) {
            Button("Delete", role: .destructive) { deleteAccount() }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This erases your reading, your bookmarks and your profile. It cannot be undone.")
        }
        .alert("Could not delete the account", isPresented: $deleteFailed) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(deleteMessage)
        }
    }

    private func setReminder(on: Bool) {
        Task {
            let result = await Reminder.set(on: on, at: reminderTime)
            let isOn = on && result
            reminderNote = (on && !result) ? "Notifications are turned off for Summa in the Settings app." : nil
            model.saveReminder(on: isOn, time: reminderTime)
            if reminderOn != isOn {
                reminderOn = isOn
            }
        }
    }

    private func signOut() {
        do {
            dismiss()
            try Auth.auth().signOut()
        } catch {
            print("😡 ERROR: Could not sign out. \(error.localizedDescription)")
        }
    }

    /// Erases the reader's saved data, then the account itself.
    /// ContentView shows the sign-in screen by itself once the account is gone.
    private func deleteAccount() {
        isDeleting = true
        Task {
            // Ask Firebase who is signed in from inside the task, so nothing
            // has to be handed across into it.
            guard let user = Auth.auth().currentUser else {
                print("😡 ERROR: Tried to delete an account with nobody signed in.")
                isDeleting = false
                return
            }
            do {
                // The data goes first: once the account is gone, the rules
                // would no longer let this phone delete it.
                try await model.eraseAllSavedData()
                try await user.delete()
                dismiss()
            } catch {
                print("😡 ERROR: Could not delete the account. \(error.localizedDescription)")
                let code = (error as NSError).code
                if code == AuthErrorCode.requiresRecentLogin.rawValue {
                    deleteMessage = "Your reading was erased, but for safety Firebase needs a fresh sign-in before it deletes the account itself. Sign out, sign in again, then tap Delete Account once more."
                } else {
                    deleteMessage = error.localizedDescription
                }
                deleteFailed = true
            }
            isDeleting = false
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
    .environment(AppModel.preview)
}
