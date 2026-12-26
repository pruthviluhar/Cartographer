import SwiftUI

struct ManageNotificationsView: View {
    @State private var alerts = LibraryAlerts.shared

    var body: some View {
        Form {
            if !alerts.enabled || !alerts.updates {
                Section {
                    Label(alerts.enabled ? "Map Updates is off" : "Notifications are off",
                          systemImage: "bell.slash")
                        .font(.headline)
                    Text("Your choices will be saved. Turn on Notifications and Map Updates in Settings to receive these alerts.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            group("Maps", topics: [.created(.map), .deleted(.map), .imported, .pinned, .unpinned,
                                    .favorited(.map), .unfavorited(.map)])
            group("Places", topics: [.created(.place), .updated(.place), .deleted(.place),
                                      .favorited(.place), .unfavorited(.place)])
            group("Routes", topics: [.created(.route), .updated(.route), .deleted(.route)])
            group("Library", topics: [.cleared])
        }
        .navigationTitle("Manage Notifications")
        .navigationBarTitleDisplayMode(.inline)
        .tint(CartographerTheme.primary)
    }

    private func group(_ title: String, topics: [LibraryChange.Topic]) -> some View {
        Section(title) {
            ForEach(topics, id: \.self) { topic in
                Toggle(topic.title, isOn: Binding(
                    get: { alerts.isAllowed(topic) },
                    set: { alerts.setAllowed($0, for: topic) }
                ))
            }
        }
    }
}
