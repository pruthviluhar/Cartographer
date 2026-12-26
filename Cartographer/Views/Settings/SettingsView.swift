//
//  SettingsView.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 31/08/26.
//

import SwiftUI
import SwiftData
import CoreLocation
import UIKit

struct SettingsView: View {

    // MARK: - Environment

    @Environment(\.modelContext)
    private var modelContext

    // MARK: - SwiftData

    @Query(sort: \MapModel.name)
    private var maps: [MapModel]

    @Query(sort: \PlaceModel.name)
    private var places: [PlaceModel]

    @Query(sort: \RouteModel.createdAt, order: .reverse)
    private var routes: [RouteModel]

    // MARK: - Settings

    @AppStorage("appearanceMode")
    private var appearanceMode = "system"

    @AppStorage("hapticsEnabled")
    private var hapticsEnabled = true

    @State private var alerts = LibraryAlerts.shared

    @AppStorage("defaultMapStyle")
    private var defaultMapStyle = "standard"

    @AppStorage("showUserLocation")
    private var showUserLocation = true

    @AppStorage("realisticElevation")
    private var realisticElevation = true

    @AppStorage("showCompass")
    private var showCompass = true

    // MARK: - State

    @State private var showClearDataAlert = false
    @State private var information: SettingsInformation?
    @State private var locationManager = CLLocationManager()
    @Environment(\.scenePhase) private var phase
    @State private var managingReminders = false
    @State private var managingNotifications = false
    @State private var clearError = false

    // MARK: - Body

    var body: some View {

        ScrollView(showsIndicators: false) {

            VStack(
                alignment: .leading,
                spacing: 24
            ) {

                appearanceSection

                settingsSection(title: "App Icon", icon: "app.badge") {
                    AppIconPicker()
                }

                notificationSection

                mapSection

                dataSection

                privacySection

                aboutSection

                versionSection
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 35)
        }
        .background(
            CartographerTheme.background
                .ignoresSafeArea()
        )
        .navigationTitle("Settings")
        .onChange(of: phase, initial: true) { _, value in
            if value == .active { refreshLocationPermission() }
        }
        .onChange(of: showUserLocation) { _, enabled in
            if enabled { locationManager.requestWhenInUseAuthorization() }
        }
        .navigationBarTitleDisplayMode(.large)

        .sheet(item: $information) { topic in
            SettingsInformationSheet(topic: topic)
        }

        .alert(
            "Clear All Data?",
            isPresented: $showClearDataAlert
        ) {

            Button(
                "Cancel",
                role: .cancel
            ) {}

            Button(
                "Delete Everything",
                role: .destructive
            ) {
                clearAllData()
            }

        } message: {

            Text(
                "This permanently removes this account’s maps, photos, places, routes and recent items from this device."
            )
        }

        .alert("Could not clear all data. Please try again.", isPresented: $clearError) {}
        .alert("Notifications", isPresented: Binding(
            get: { alerts.issue != nil && !managingReminders }, set: { if !$0 { alerts.issue = nil } }
        )) {
            if alerts.denied { Button("Open Settings") { openNotificationSettings() } }
            Button("OK", role: .cancel) { alerts.issue = nil }
        } message: { Text(alerts.issue ?? "") }
        .navigationDestination(isPresented: $managingNotifications) { ManageNotificationsView() }
        .navigationDestination(isPresented: $managingReminders) { PlaceRemindersView() }
    }
}


// MARK: - Appearance

private extension SettingsView {

    var appearanceSection: some View {

        settingsSection(
            title: "Appearance",
            icon: "paintbrush.fill"
        ) {

            VStack(spacing: 0) {

                settingRow(
                    icon: "circle.lefthalf.filled",
                    title: "Appearance",
                    subtitle: appearanceName
                ) {

                    Picker(
                        "Appearance",
                        selection: $appearanceMode
                    ) {

                        Text("System")
                            .tag("system")

                        Text("Light")
                            .tag("light")

                        Text("Dark")
                            .tag("dark")
                    }
                    .pickerStyle(.menu)
                    .tint(CartographerTheme.primary)
                }

                divider

                toggleRow(
                    icon: "hand.tap.fill",
                    title: "Haptic Feedback",
                    subtitle: "Feel feedback when interacting with the app",
                    isOn: $hapticsEnabled
                ) {
                    if hapticsEnabled {
                        UIImpactFeedbackGenerator(
                            style: .medium
                        ).impactOccurred()
                    }
                }
            }
        }
    }

    var appearanceName: String {

        switch appearanceMode {

        case "light":
            return "Light"

        case "dark":
            return "Dark"

        default:
            return "System"
        }
    }
}


// MARK: - Notifications

private extension SettingsView {

    var notificationSection: some View {
        settingsSection(title: "Notifications", icon: "bell.fill") {
            toggleRow(icon: "bell", title: "Notifications",
                      subtitle: alerts.denied ? "Disabled in iOS Settings" : "Allow alerts for this account",
                      isOn: Binding(get: { alerts.enabled }, set: alerts.setEnabled))
                .disabled(alerts.requesting)
            if alerts.denied {
                Button("Open Notification Settings") { openNotificationSettings() }
                    .padding(.vertical, 10)
            }
            divider
            actionRow(icon: "slider.horizontal.3", title: "Manage Notifications") {
                managingNotifications = true
            }
            divider
            Group {
                toggleRow(icon: "mappin.and.ellipse", title: "Place Reminders",
                          subtitle: "Set a date and time for a saved place",
                          isOn: Binding(get: { alerts.enabled && alerts.reminders }, set: alerts.setReminders))
                if alerts.enabled && alerts.reminders {
                    divider
                    actionRow(icon: "calendar.badge.clock", title: "Manage Reminders") {
                        managingReminders = true
                    }
                }
                divider
                toggleRow(icon: "arrow.triangle.2.circlepath", title: "Map Updates",
                          subtitle: "Get alerts when maps, places or routes change",
                          isOn: Binding(get: { alerts.enabled && alerts.updates }, set: alerts.setUpdates))
            }
            .disabled(!alerts.enabled || alerts.requesting)
            .opacity(alerts.enabled ? 1 : 0.55)
        }
    }

    func openNotificationSettings() {
        if let url = URL(string: UIApplication.openNotificationSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}


// MARK: - Map

private extension SettingsView {

    func refreshLocationPermission() {
        if [.denied, .restricted].contains(locationManager.authorizationStatus) {
            showUserLocation = false
        }
    }

    var mapSection: some View {

        settingsSection(
            title: "Map",
            icon: "map.fill"
        ) {

            VStack(spacing: 0) {

                settingRow(
                    icon: "map",
                    title: "Default Map Style",
                    subtitle: mapStyleName
                ) {

                    Picker(
                        "Default Map Style",
                        selection: $defaultMapStyle
                    ) {

                        Text("Standard")
                            .tag("standard")

                        Text("Satellite")
                            .tag("satellite")

                        Text("Hybrid")
                            .tag("hybrid")
                    }
                    .pickerStyle(.menu)
                    .tint(CartographerTheme.primary)
                }

                divider

                toggleRow(
                    icon: "location.fill",
                    title: "Show User Location",
                    subtitle: "Show your current location on maps",
                    isOn: $showUserLocation
                )
                if [.denied, .restricted].contains(locationManager.authorizationStatus) {
                    Button("Open Location Settings") {
                        if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
                    }
                    .padding(.vertical, 10)
                }

                divider

                toggleRow(
                    icon: "mountain.2.fill",
                    title: "Realistic Elevation",
                    subtitle: "Display realistic terrain elevation",
                    isOn: $realisticElevation
                )

                divider

                toggleRow(
                    icon: "location.north.fill",
                    title: "Show Compass",
                    subtitle: "Show the compass on map screens",
                    isOn: $showCompass
                )
            }
        }
    }

    var mapStyleName: String {

        switch defaultMapStyle {

        case "satellite":
            return "Satellite"

        case "hybrid":
            return "Hybrid"

        default:
            return "Standard"
        }
    }
}


// MARK: - Data

private extension SettingsView {

    var dataSection: some View {

        settingsSection(
            title: "Data & Storage",
            icon: "externaldrive.fill"
        ) {

            VStack(spacing: 0) {

                dataRow(
                    icon: "map.fill",
                    title: "Maps",
                    value: maps.count
                )

                divider

                dataRow(
                    icon: "mappin",
                    title: "Saved Places",
                    value: places.count
                )

                divider

                dataRow(
                    icon: "point.topleft.down.curvedto.point.bottomright.up",
                    title: "Saved Routes",
                    value: routes.count
                )

                divider

                Button {

                    showClearDataAlert = true

                } label: {

                    HStack(spacing: 13) {

                        Image(
                            systemName: "trash.fill"
                        )
                        .font(
                            .system(
                                size: 16,
                                weight: .semibold
                            )
                        )
                        .foregroundStyle(
                            CartographerTheme.destructive
                        )
                        .frame(
                            width: 30
                        )

                        Text("Clear All Data")
                            .font(
                                .system(
                                    size: 14,
                                    weight: .semibold
                                )
                            )
                            .foregroundStyle(
                                CartographerTheme.destructive
                            )

                        Spacer()

                        Image(
                            systemName: "chevron.right"
                        )
                        .font(
                            .system(size: 11, weight: .bold)
                        )
                        .foregroundStyle(
                            CartographerTheme.textSecondary
                        )
                    }
                    .padding(.vertical, 15)
                }
                .buttonStyle(.plain)
            }
        }
    }

    func clearAllData() {

        let hadData = !maps.isEmpty || !places.isEmpty || !routes.isEmpty
        let thumbnails = maps.compactMap(\.localThumbnail)
        do {
            try modelContext.transaction {
                for point in try modelContext.fetch(FetchDescriptor<RoutePointModel>()) { modelContext.delete(point) }
                for route in routes { modelContext.delete(route) }
                for place in places { modelContext.delete(place) }
                for map in maps { modelContext.delete(map) }
            }
            alerts.clearLibrary()
            RecentItemsManager.shared.clearAll()
            for url in thumbnails where FileManager.default.fileExists(atPath: url.path) {
                try FileManager.default.removeItem(at: url)
            }
            if hadData { alerts.report(.cleared) }
            print(
                "✅ Cartographer: All data deleted successfully."
            )

        } catch {
            modelContext.rollback()
            clearError = true

            print(
                "❌ Cartographer: Failed to clear data: \(error)"
            )
        }
    }
}


// MARK: - Privacy

private extension SettingsView {

    var privacySection: some View {

        settingsSection(
            title: "Privacy",
            icon: "lock.shield.fill"
        ) {

            VStack(spacing: 0) {

                actionRow(
                    icon: "hand.raised.fill",
                    title: "Privacy Policy"
                ) {

                    information = .privacy
                }

                divider

                actionRow(
                    icon: "doc.text.fill",
                    title: "Terms & Conditions"
                ) {

                    information = .terms
                }
            }
        }
    }
}


// MARK: - About

private extension SettingsView {

    var aboutSection: some View {

        settingsSection(
            title: "About",
            icon: "info.circle.fill"
        ) {

            VStack(spacing: 0) {

                actionRow(
                    icon: "info.circle",
                    title: "About Cartographer"
                ) {

                    information = .about
                }

                divider

                actionRow(
                    icon: "sparkles",
                    title: "What's New"
                ) {

                    information = .whatsNew
                }
            }
        }
    }
}


// MARK: - Version

private extension SettingsView {

    var versionSection: some View {

        VStack(spacing: 4) {

            Image(systemName: "map.fill")
                .font(.system(size: 28))
                .foregroundStyle(
                    CartographerTheme.primary
                )

            Text("Cartographer")
                .font(
                    .system(
                        size: 16,
                        weight: .bold,
                        design: .rounded
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )

            Text("Version " + (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"))
                .font(
                    .system(size: 12)
                )
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 5)
    }
}


// MARK: - Reusable UI

private extension SettingsView {

    func settingsSection<Content: View>(
        title: String,
        icon: String,
        @ViewBuilder content: () -> Content
    ) -> some View {

        VStack(
            alignment: .leading,
            spacing: 10
        ) {

            HStack(spacing: 7) {

                Image(systemName: icon)
                    .font(
                        .system(
                            size: 12,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.primary
                    )

                Text(title)
                    .font(
                        .system(
                            size: 13,
                            weight: .bold,
                            design: .rounded
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textPrimary
                    )
            }

            VStack(spacing: 0) {

                content()
            }
            .padding(.horizontal, 15)
            .background {
                CartographerTheme.cardBackground
            }
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 18,
                    style: .continuous
                )
            )
            .overlay {

                RoundedRectangle(
                    cornerRadius: 18,
                    style: .continuous
                )
                .stroke(
                    CartographerTheme.divider,
                    lineWidth: 1
                )
            }
        }
    }

    func settingRow<Control: View>(
        icon: String,
        title: String,
        subtitle: String,
        @ViewBuilder control: () -> Control
    ) -> some View {

        HStack(spacing: 13) {

            Image(systemName: icon)
                .font(
                    .system(
                        size: 16,
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.primary
                )
                .frame(width: 30)

            VStack(
                alignment: .leading,
                spacing: 3
            ) {

                Text(title)
                    .font(
                        .system(
                            size: 14,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textPrimary
                    )

                Text(subtitle)
                    .font(
                        .system(size: 11)
                    )
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                    )
            }

            Spacer()

            control()
        }
        .padding(.vertical, 14)
    }

    func toggleRow(
        icon: String,
        title: String,
        subtitle: String,
        isOn: Binding<Bool>,
        onChange: (() -> Void)? = nil
    ) -> some View {

        HStack(spacing: 13) {

            Image(systemName: icon)
                .font(
                    .system(
                        size: 16,
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.primary
                )
                .frame(width: 30)

            VStack(
                alignment: .leading,
                spacing: 3
            ) {

                Text(title)
                    .font(
                        .system(
                            size: 14,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textPrimary
                    )

                Text(subtitle)
                    .font(
                        .system(size: 11)
                    )
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                    )
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()

            Toggle(
                "",
                isOn: isOn
            )
            .labelsHidden()
            .accessibilityLabel(title)
            .tint(
                CartographerTheme.primary
            )
            .onChange(of: isOn.wrappedValue) {
                onChange?()
            }
        }
        .padding(.vertical, 10)
    }

    func dataRow(
        icon: String,
        title: String,
        value: Int
    ) -> some View {

        HStack(spacing: 13) {

            Image(systemName: icon)
                .font(
                    .system(
                        size: 16,
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.primary
                )
                .frame(width: 30)

            Text(title)
                .font(
                    .system(
                        size: 14,
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )

            Spacer()

            Text("\(value)")
                .font(
                    .system(
                        size: 14,
                        weight: .bold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.primary
                )
        }
        .padding(.vertical, 14)
    }

    func actionRow(
        icon: String,
        title: String,
        action: @escaping () -> Void
    ) -> some View {

        Button {

            action()

        } label: {

            HStack(spacing: 13) {

                Image(systemName: icon)
                    .font(
                        .system(
                            size: 16,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.primary
                    )
                    .frame(width: 30)

                Text(title)
                    .font(
                        .system(
                            size: 14,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textPrimary
                    )

                Spacer()

                Image(
                    systemName: "chevron.right"
                )
                .font(
                    .system(
                        size: 11,
                        weight: .bold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
            }
            .padding(.vertical, 15)
        }
        .buttonStyle(.plain)
    }

    var divider: some View {

        Rectangle()
            .fill(
                CartographerTheme.divider
            )
            .frame(height: 1)
    }
}


// MARK: - Preview

#Preview("Settings") {

    NavigationStack {

        SettingsView()
    }
    .modelContainer(
        for: [
            MapModel.self,
            PlaceModel.self,
            RouteModel.self,
            RoutePointModel.self
        ]
    )
}
