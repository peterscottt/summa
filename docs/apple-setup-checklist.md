# SUM-02: Apple account and entitlement checklist

These steps are Peter's to do: they involve his Apple ID, a payment, and legal agreements. Do them in order. Steps 1 to 4 should happen this week, because Apple's approval of step 4 is the slowest thing in the whole project.

Details of Apple's forms change. Where this list and Apple's page disagree, trust Apple's page and tell Claude so the list gets fixed.

## 1. Decide: personal or company

| | Personal (individual) | Company (organization) |
| --- | --- | --- |
| Seller name on the App Store | Your legal name | The company's legal name |
| What you need | Apple ID with two-factor on | A legal entity, a D-U-N-S number, a company website, authority to sign |
| Time to enroll | Usually a day or two | Often longer, because of D-U-N-S and verification |
| Cost | US$99 a year | US$99 a year |

Moving from personal to company later is possible but means contacting Apple. If no company exists yet, personal is the fast path.

Decision: ______

## 2. Enroll

- [ ] Go to developer.apple.com/programs/enroll and enroll with the Apple ID you want to own the app.
- [ ] Pay and accept the agreements.
- [ ] Wait for the confirmation email. Tell Claude when it arrives.

## 3. Create the identifiers

- [ ] Pick the bundle ID. Suggested shape: `com.<yourname or company>.summa`. This cannot be changed after the app ships. The repo uses the placeholder `com.summaapp.ios` until you choose.
- [ ] Find your Team ID (developer.apple.com → Account → Membership details) and give it to Claude. It is not a secret.
- [ ] In Certificates, Identifiers & Profiles, register the App ID with that bundle ID. Tick **Family Controls** and **App Groups** if they are offered.
- [ ] In App Store Connect, create the app record (name "Summa App" or your final name, primary language English, that bundle ID). The app does not need to be finished.

## 4. Request the Family Controls (Distribution) entitlement

- [ ] Open Apple's request form: developer.apple.com/contact/request/family-controls-distribution
- [ ] Fill it in. Suggested wording for the description, edit freely:

> Summa App is a daily reading app for Thomas Aquinas's Summa Theologiae. The reader chooses how many minutes to read each day. As an optional commitment tool, the reader can pick apps on their own device to keep shielded until that day's reading is done. The reader chooses the apps with Apple's FamilyActivityPicker, authorizes with their own Face ID or passcode (individual authorization, not parental control), and can turn the feature off at any time in the app or in Settings. The app never learns which apps were chosen and no Screen Time data leaves the device. There is no server and no account. We use FamilyControls for authorization and the picker, ManagedSettings to apply and lift the shield, ManagedSettingsUI for a custom shield, and DeviceActivity to re-apply the shield each morning.

- [ ] Submit, and note the date here: ______
- [ ] Forward Apple's reply to Claude when it comes. Developers report waits from a few days to over a month.

## 5. Get the phone ready for the lock proof (after step 2)

- [ ] In Xcode → Settings → Accounts, sign in with the enrolled Apple ID.
- [ ] Connect your iPhone by cable, trust the Mac, and turn on Developer Mode (Settings → Privacy & Security → Developer Mode).
- [ ] Tell Claude the phone's iOS version.

## One thing to confirm

- [ ] Before paying, try this: in Xcode, with your free Personal Team selected, see whether **Family Controls** can be added under Signing & Capabilities. Claude believes it cannot, which is why enrollment comes first. If it can, the lock proof can start before enrollment finishes.

## What Claude is doing meanwhile

Building the daily session on the simulator (SUM-03 to SUM-10). None of that waits on Apple.
