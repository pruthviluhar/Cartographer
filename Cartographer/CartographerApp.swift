import SwiftUI
import SwiftData

@main
struct CartographerApp: App {

    @State private var router = AppRouter()

    // MARK: - Settings

    @AppStorage("appearanceMode")
    private var appearanceMode = "system"

    var body: some Scene {

        WindowGroup {

            Group {

                if router.showHome {
                    MainTabView()
                } else {
                    WelcomeView()
                }
            }
            .environment(router)

            // MARK: - Appearance

            .preferredColorScheme(selectedColorScheme)
        }
        .modelContainer(
            CartographerModelContainer.shared
        )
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
