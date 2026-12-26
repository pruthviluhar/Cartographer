import SwiftUI
import SwiftData

struct PlaceRemindersView: View {
    @Query(sort: \PlaceModel.name) private var places: [PlaceModel]
    @State private var search = ""
    @State private var alerts = LibraryAlerts.shared

    var body: some View {
        let results = places.filter { search.isEmpty || $0.name.localizedStandardContains(search) ||
            ($0.map?.name ?? "").localizedStandardContains(search) }
        List {
            ForEach(results) { place in
                PlaceReminderButton(place: place, showName: true)
            }
        }
        .overlay {
            if places.isEmpty {
                ContentUnavailableView("No Saved Places", systemImage: "mappin.circle",
                    description: Text("Save a place on a map to set a reminder."))
            } else if results.isEmpty { ContentUnavailableView.search(text: search) }
        }
        .navigationTitle("Place Reminders")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $search, prompt: "Search places or maps")
        .alert("Place Reminders", isPresented: Binding(
            get: { alerts.issue != nil }, set: { if !$0 { alerts.issue = nil } }
        )) { Button("OK") { alerts.issue = nil } } message: { Text(alerts.issue ?? "") }
    }
}

struct PlaceReminderButton: View {
    let place: PlaceModel
    var showName = false
    @State private var alerts = LibraryAlerts.shared
    @State private var editing = false
    @State private var date = Date.now

    var body: some View {
        if alerts.enabled && alerts.reminders {
            TimelineView(.everyMinute) { timeline in
                let upcoming = alerts.dates[place.id].flatMap { $0 > timeline.date ? $0 : nil }
                Button {
                    let nextHour = Date.now.addingTimeInterval(3600)
                    date = upcoming ?? Calendar.current.dateInterval(of: .minute, for: nextHour)?.start ?? nextHour
                    editing = true
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: upcoming == nil ? "bell" : "bell.fill")
                            .foregroundStyle(CartographerTheme.primary)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(showName ? place.name : "Place Reminder").font(.headline)
                            if showName, let name = place.map?.name { Text(name).font(.caption).foregroundStyle(.secondary) }
                            Text(upcoming?.formatted(date: .abbreviated, time: .shortened) ?? "Set a reminder")
                                .font(.subheadline).foregroundStyle(CartographerTheme.primary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").font(.caption).foregroundStyle(.secondary)
                    }
                    .contentShape(Rectangle())
                    .padding(.vertical, 6)
                }
                .buttonStyle(.plain)
                .sheet(isPresented: $editing) {
                    NavigationStack {
                        Form {
                            Section(place.name) {
                                DatePicker("Remind me", selection: $date, in: Date.now...,
                                           displayedComponents: [.date, .hourAndMinute])
                            }
                            if upcoming != nil {
                                Button("Remove Reminder", role: .destructive) {
                                    alerts.setDate(nil, for: place.id)
                                    editing = false
                                }
                            }
                        }
                        .navigationTitle("Place Reminder")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("Cancel") { editing = false }
                            }
                            ToolbarItem(placement: .confirmationAction) {
                                Button("Save") {
                                    alerts.setDate(date, for: place.id)
                                    if alerts.issue == nil { editing = false }
                                }.disabled(date <= timeline.date)
                            }
                        }
                        .alert("Couldn’t set reminder", isPresented: Binding(
                            get: { alerts.issue != nil }, set: { if !$0 { alerts.issue = nil } }
                        )) { Button("OK") { alerts.issue = nil } } message: { Text(alerts.issue ?? "") }
                    }
                    .presentationDetents([.medium, .large])
                }
            }
        }
    }
}
