import SwiftUI
import SwiftData

struct AccountMaps: View {
    let uid: String
    @Environment(\.scenePhase) private var phase
    @State private var container: ModelContainer?
    @State private var failed = false
    @EnvironmentObject private var auth: AuthenticationViewModel

    var body: some View {
        Group {
            if let container {
                MainTabView()
                    .modelContainer(container)
                    .onReceive(NotificationCenter.default.publisher(for: ModelContext.didSave, object: container.mainContext)) { _ in
                        LibraryAlerts.shared.librarySaved(context: container.mainContext)
                        if UserDefaults.standard.object(forKey: "hapticsEnabled") as? Bool ?? true {
                            UINotificationFeedbackGenerator().notificationOccurred(.success)
                        }
                    }
                    .onChange(of: phase) { _, newPhase in
                        if newPhase == .active { LibraryAlerts.shared.refresh() }
                    }
            } else if failed {
                ContentUnavailableView {
                    Label("Cannot open saved maps", systemImage: "externaldrive.badge.exclamationmark")
                } actions: {
                    Button("Retry", action: open)
                    Button("Sign out") { auth.signOut() }
                }
            } else {
                ProgressView().task { open() }
            }
        }
    }

    private func open() {
        // Never assign the unowned, pre-login store to an arbitrary account.
        let key = uid.utf8.map { String(format: "%02x", $0) }.joined()
        let schema = Schema([MapModel.self, PlaceModel.self, RouteModel.self, RoutePointModel.self])
        do {
            let configuration = ModelConfiguration("Maps-" + key, schema: schema, cloudKitDatabase: .none)
            let opened = try ModelContainer(for: schema, configurations: [configuration])
            let places = try opened.mainContext.fetch(FetchDescriptor<PlaceModel>())
            LibraryAlerts.shared.start(key, places: places)
            container = opened
            RecentItemsManager.shared.selectAccount(key)
        } catch {
            failed = true
        }
    }
}
