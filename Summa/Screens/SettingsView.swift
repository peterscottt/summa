import SummaKit
import SwiftUI
import UserNotifications

struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @State private var editingPace = false
    @State private var reminderOn = false
    @State private var reminderTime = Date()
    @State private var reminderNote: String?

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                BackLinkView(title: "Map") { model.showingSettings = false }
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.top, 6)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Settings")
                        .font(Theme.display(40))
                        .accessibilityAddTraits(.isHeader)

                    SectionLabelView(title: "Reading").padding(.top, 22)
                    Button {
                        model.cycleTextSize()
                    } label: {
                        row("Text size", value: model.textSizeName, chevron: true)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("settingsTextSize")
                    divider
                    Button {
                        editingPace = true
                    } label: {
                        row("Minutes a day", value: "\(model.minutesPerDay)", chevron: true)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("settingsPace")

                    SectionLabelView(title: "Reminder").padding(.top, 16)
                    Button {
                        setReminder(on: !reminderOn)
                    } label: {
                        HStack {
                            Text("Daily reminder").font(Theme.serif(17))
                            Spacer()
                            SquareSwitch(isOn: reminderOn)
                        }
                        .frame(minHeight: 50)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Daily reminder")
                    .accessibilityValue(reminderOn ? "On" : "Off")
                    .accessibilityAddTraits(.isButton)
                    .accessibilityIdentifier("settingsReminder")
                    if reminderOn {
                        divider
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
                    row("Locked apps", value: "Not available yet", chevron: false)

                    SectionLabelView(title: "About").padding(.top, 16)
                    row("Translation", value: "English Dominican Province", chevron: false)
                    divider
                    row("Version", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "", chevron: false)
                }
                .padding(.horizontal, Theme.pagePadding)
                .padding(.top, 8)
                .padding(.bottom, 30)
            }
        }
        .foregroundStyle(Theme.text)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.eggshell.ignoresSafeArea())
        .fullScreenCover(isPresented: $editingPace) {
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
        .onAppear {
            reminderOn = model.reminderOn
            reminderTime = model.reminderTime
        }
    }

    private var divider: some View {
        Theme.hairline.frame(height: 1)
    }

    private func row(_ title: String, value: String, chevron: Bool) -> some View {
        HStack(spacing: 12) {
            Text(title).font(Theme.serif(17))
            Spacer()
            Text(value).font(Theme.serif(15)).foregroundStyle(Theme.quiet)
            if chevron {
                Chevron().stroke(Theme.green, style: StrokeStyle(lineWidth: 1.8)).frame(width: 6, height: 11)
            }
        }
        .frame(minHeight: 50)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func setReminder(on: Bool) {
        Task {
            let result = await Reminder.set(on: on, at: reminderTime)
            reminderOn = on && result
            reminderNote = (on && !result) ? "Notifications are turned off for Summa in the Settings app." : nil
            model.saveReminder(on: reminderOn, time: reminderTime)
        }
    }
}

/// The square on-off switch from the designs.
struct SquareSwitch: View {
    let isOn: Bool

    var body: some View {
        ZStack(alignment: isOn ? .trailing : .leading) {
            Rectangle().fill(isOn ? Theme.green : Color.clear)
            Rectangle().strokeBorder(Theme.green, lineWidth: 1.5)
            Rectangle()
                .fill(isOn ? Theme.eggshell : Theme.green)
                .frame(width: 20, height: 20)
                .padding(4)
        }
        .frame(width: 50, height: 28)
        .animation(.easeOut(duration: 0.12), value: isOn)
    }
}

/// The daily reminder: one local notification that repeats at the chosen time.
enum Reminder {
    static let identifier = "daily-reminder"

    /// Turns the reminder on or off. Returns false when it was asked to turn on
    /// but the reader has not allowed notifications.
    static func set(on: Bool, at time: Date) async -> Bool {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        guard on else { return true }
        var allowed = false
        do {
            allowed = try await center.requestAuthorization(options: [.alert, .sound])
        } catch {
            print("😡 ERROR: Could not ask for permission to send notifications. \(error.localizedDescription)")
        }
        guard allowed else { return false }
        let content = UNMutableNotificationContent()
        content.title = "Summa"
        content.body = "Today's reading is waiting."
        content.sound = .default
        let parts = Calendar.current.dateComponents([.hour, .minute], from: time)
        let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: true)
        do {
            try await center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
            return true
        } catch {
            print("😡 ERROR: Could not schedule the daily reminder. \(error.localizedDescription)")
            return false
        }
    }
}
