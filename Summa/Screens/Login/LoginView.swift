import FirebaseAuth
import SwiftUI

/// The sign-in screen. There is no navigation here: ContentView switches to the
/// app by itself as soon as Firebase reports that someone is signed in.
struct LoginView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var alertIsPresented = false
    @State private var alertMessage = ""
    @State private var alertTitle = "Could not sign in"
    @State private var isWorking = false

    var body: some View {
        VStack(spacing: 0) {
            TilePatternView(tile: 44).frame(height: 44).clipped()
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Summa")
                        .font(Theme.display(48))
                        .padding(.top, 28)
                        .accessibilityAddTraits(.isHeader)
                    Text("Sign in to keep your reading on every phone.")
                        .font(Theme.serif(17))
                        .foregroundStyle(Theme.quiet)
                        .padding(.top, 8)

                    SectionLabelView(title: "Email").padding(.top, 28)
                    TextField("you@example.com", text: $email)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.emailAddress)
                        .textContentType(.username)
                        .submitLabel(.next)
                        .font(Theme.serif(17))
                        .frame(minHeight: 50)
                        .accessibilityIdentifier("loginEmail")
                    SettingsDividerView()

                    SectionLabelView(title: "Password").padding(.top, 16)
                    SecureField("At least 6 characters", text: $password)
                        .textContentType(.password)
                        .submitLabel(.done)
                        .font(Theme.serif(17))
                        .frame(minHeight: 50)
                        .accessibilityIdentifier("loginPassword")
                    SettingsDividerView()

                    Button("Sign In") { signIn() }
                        .buttonStyle(.glassProminent)
                        .buttonSizing(.flexible)
                        .controlSize(.large)
                        .font(Theme.display(22))
                        .tint(Theme.green)
                        .foregroundStyle(Theme.eggshell)
                        .disabled(email.isEmpty || password.isEmpty || isWorking)
                        .accessibilityIdentifier("loginSignIn")
                        .padding(.top, 28)

                    Button("Create Account") { createAccount() }
                        .buttonStyle(.glassProminent)
                        .buttonSizing(.flexible)
                        .controlSize(.large)
                        .font(Theme.display(22))
                        .tint(Theme.green)
                        .foregroundStyle(Theme.eggshell)
                        .disabled(isWorking)
                        .accessibilityIdentifier("loginCreateAccount")
                        .padding(.top, 12)
                }
                .padding(.horizontal, Theme.pagePadding)
                .padding(.bottom, 30)
            }
            // Dragging the page down puts the keyboard away.
            .scrollDismissesKeyboard(.interactively)
        }
        .foregroundStyle(Theme.text)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.eggshell.ignoresSafeArea())
        .alert(alertTitle, isPresented: $alertIsPresented) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(alertMessage)
        }
    }

    /// Signs in with the email and password typed above.
    func signIn() {
        isWorking = true
        Task {
            do {
                try await Auth.auth().signIn(withEmail: email, password: password)
            } catch {
                print("😡 ERROR: Could not sign in \(email). \(error)")
                alertTitle = "Could not sign in"
                alertMessage = error.localizedDescription
                alertIsPresented = true
            }
            isWorking = false
        }
    }

    /// Makes a new account from the email and password typed above.
    func createAccount() {
        // The same two boxes make a new account, so say so when they are empty.
        if email.isEmpty || password.isEmpty {
            alertTitle = "Email and password needed"
            alertMessage = "Type your email and a new password in the boxes above, then tap Create Account."
            alertIsPresented = true
            return
        }
        isWorking = true
        Task {
            do {
                try await Auth.auth().createUser(withEmail: email, password: password)
            } catch {
                print("😡 ERROR: Could not create an account for \(email). \(error)")
                alertTitle = "Could not sign in"
                alertMessage = error.localizedDescription
                alertIsPresented = true
            }
            isWorking = false
        }
    }
}
