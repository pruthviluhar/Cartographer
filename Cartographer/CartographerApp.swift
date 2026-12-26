
import SwiftUI
import SwiftData
import FirebaseCore
import FirebaseAuth

@main
struct CartographerApp: App {

    // MARK: - App State

    @State private var router: AppRouter
    @StateObject private var authenticationViewModel: AuthenticationViewModel

    // MARK: - Settings

    @AppStorage("appearanceMode")
    private var appearanceMode = "system"

    // MARK: - Initialization

    init() {

        // Configure Firebase
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
        }

        // Initialize Router
        _router = State(
            initialValue: AppRouter()
        )

        // Initialize Authentication ViewModel
        _authenticationViewModel = StateObject(
            wrappedValue: AuthenticationViewModel()
        )
    }

    // MARK: - App Scene

    var body: some Scene {

        WindowGroup {

            ZStack {
                if let user = authenticationViewModel.currentUser {
                    AccountMaps(uid: user.uid).id(user.uid)
                } else {
                    switch router.destination {
                    case .welcome, .home:
                        WelcomeView()
                    case .login:
                        LoginView(
                            viewModel: authenticationViewModel,
                            onSignUp: { router.goToSignUp() },
                            onForgotPassword: { router.goToForgotPassword() }
                        )
                    case .signUp:
                        SignUpView(
                            viewModel: authenticationViewModel,
                            onSignIn: { router.goToLogin() }
                        )
                    case .forgotPassword:
                        ForgotPasswordView(
                            viewModel: authenticationViewModel,
                            onBackToLogin: { router.goToLogin() }
                        )
                    }
                }
            }

            // MARK: Environment

            .environment(router)
            .environmentObject(authenticationViewModel)

            // MARK: Appearance

            .modifier(IconAppearanceSync())
            .preferredColorScheme(selectedColorScheme)

            .onChange(of: authenticationViewModel.isAuthenticated) { _, signedIn in
                if !signedIn { router.goToWelcome() }
            }
            .onChange(of: router.destination) { _, _ in
                authenticationViewModel.clearMessages()
                authenticationViewModel.password = ""
                authenticationViewModel.confirmPassword = ""
            }
        }
    }

    // MARK: - Appearance Helper

    private var selectedColorScheme: ColorScheme? {

        switch appearanceMode {

        case "light":
            return .light

        case "dark":
            return .dark

        default:
            return nil
        }
    }
}
