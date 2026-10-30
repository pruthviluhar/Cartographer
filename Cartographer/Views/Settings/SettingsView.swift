//
//  SettingsView.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 31/08/26.
//

import SwiftUI
import SwiftData
import UserNotifications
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

    @AppStorage("notificationsEnabled")
    private var notificationsEnabled = true

    @AppStorage("placeReminders")
    private var placeReminders = true

    @AppStorage("mapUpdates")
    private var mapUpdates = true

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
    @State private var showAbout = false
    @State private var showPrivacy = false
    @State private var showTerms = false
    @State private var showWhatsNew = false
    @State private var showNotificationAlert = false
    @State private var notificationMessage = ""

    // MARK: - Body

    var body: some View {

        ScrollView(showsIndicators: false) {

            VStack(
                alignment: .leading,
                spacing: 24
            ) {

                appearanceSection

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
        .navigationBarTitleDisplayMode(.large)

        .sheet(isPresented: $showAbout) {
            aboutSheet
        }

        .sheet(isPresented: $showPrivacy) {
            informationSheet(
                title: "Privacy Policy",
                text: privacyText
            )
        }

        .sheet(isPresented: $showTerms) {
            informationSheet(
                title: "Terms & Conditions",
                text: termsText
            )
        }

        .sheet(isPresented: $showWhatsNew) {
            whatsNewSheet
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
                "This will permanently delete all maps, places, routes and route points from Cartographer."
            )
        }

        .alert(
            "Notifications",
            isPresented: $showNotificationAlert
        ) {

            Button("OK", role: .cancel) {}

        } message: {

            Text(notificationMessage)
        }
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

        settingsSection(
            title: "Notifications",
            icon: "bell.fill"
        ) {

            VStack(spacing: 0) {

                toggleRow(
                    icon: "bell",
                    title: "Notifications",
                    subtitle: "Allow Cartographer to send notifications",
                    isOn: $notificationsEnabled
                ) {
                    handleNotificationChange()
                }

                divider

                toggleRow(
                    icon: "mappin.and.ellipse",
                    title: "Place Reminders",
                    subtitle: "Receive reminders about saved places",
                    isOn: $placeReminders
                ) {

                    if placeReminders {
                        requestNotificationPermissionIfNeeded()
                    }
                }

                divider

                toggleRow(
                    icon: "arrow.triangle.2.circlepath",
                    title: "Map Updates",
                    subtitle: "Receive updates related to your maps",
                    isOn: $mapUpdates
                ) {

                    if mapUpdates {
                        requestNotificationPermissionIfNeeded()
                    }
                }
            }
        }
    }

    func handleNotificationChange() {

        if notificationsEnabled {

            requestNotificationPermissionIfNeeded()

        } else {

            notificationMessage =
                "Notifications are disabled in Cartographer. You can enable them again anytime from Settings."

            showNotificationAlert = true
        }
    }

    func requestNotificationPermissionIfNeeded() {

        UNUserNotificationCenter.current()
            .requestAuthorization(
                options: [.alert, .badge, .sound]
            ) { granted, error in

                DispatchQueue.main.async {

                    if let error {

                        print(
                            "Notification permission error: \(error.localizedDescription)"
                        )

                        return
                    }

                    if granted {

                        print(
                            "✅ Notification permission granted."
                        )

                    } else {

                        notificationMessage =
                            "Notification permission was denied. You can enable it from the iPhone Settings app."

                        showNotificationAlert = true
                    }
                }
            }
    }
}


// MARK: - Map

private extension SettingsView {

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

        let routePoints =
            (try? modelContext.fetch(
                FetchDescriptor<RoutePointModel>()
            )) ?? []

        for point in routePoints {
            modelContext.delete(point)
        }

        for route in routes {
            modelContext.delete(route)
        }

        for place in places {
            modelContext.delete(place)
        }

        for map in maps {
            modelContext.delete(map)
        }

        do {

            try modelContext.save()

            print(
                "✅ Cartographer: All data deleted successfully."
            )

        } catch {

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

                    showPrivacy = true
                }

                divider

                actionRow(
                    icon: "doc.text.fill",
                    title: "Terms & Conditions"
                ) {

                    showTerms = true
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

                    showAbout = true
                }

                divider

                actionRow(
                    icon: "sparkles",
                    title: "What's New"
                ) {

                    showWhatsNew = true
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

            Text("Version 1.0.0")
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
                    .lineLimit(2)
            }

            Spacer()

            Toggle(
                "",
                isOn: isOn
            )
            .labelsHidden()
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


// MARK: - About Sheet

private extension SettingsView {

    var aboutSheet: some View {

        NavigationStack {

            ScrollView {

                VStack(spacing: 24) {

                    Image(systemName: "map.fill")
                        .font(.system(size: 52))
                        .foregroundStyle(
                            CartographerTheme.primaryGradient
                        )
                        .padding(.top, 30)

                    Text("Cartographer")
                        .font(
                            .system(
                                size: 28,
                                weight: .bold,
                                design: .rounded
                            )
                        )
                        .foregroundStyle(
                            CartographerTheme.textPrimary
                        )

                    Text(
                        "Your personal map annotation and route planning companion."
                    )
                    .font(.system(size: 15))
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                    )
                    .multilineTextAlignment(.center)

                    VStack(
                        alignment: .leading,
                        spacing: 14
                    ) {

                        aboutFeature(
                            icon: "mappin.and.ellipse",
                            title: "Save Places",
                            text: "Save important locations directly to your maps."
                        )

                        aboutFeature(
                            icon: "point.topleft.down.curvedto.point.bottomright.up",
                            title: "Create Routes",
                            text: "Build routes using custom waypoints."
                        )

                        aboutFeature(
                            icon: "square.and.arrow.up",
                            title: "Organize Adventures",
                            text: "Keep your travel plans organized in one place."
                        )
                    }
                    .padding(.top, 10)
                }
                .padding(24)
            }
            .background(
                CartographerTheme.background
                    .ignoresSafeArea()
            )
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {

                ToolbarItem(
                    placement: .topBarTrailing
                ) {

                    Button("Done") {
                        showAbout = false
                    }
                    .foregroundStyle(
                        CartographerTheme.primary
                    )
                }
            }
        }
    }

    func aboutFeature(
        icon: String,
        title: String,
        text: String
    ) -> some View {

        HStack(
            alignment: .top,
            spacing: 14
        ) {

            Image(systemName: icon)
                .font(
                    .system(
                        size: 18,
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.primary
                )
                .frame(
                    width: 30
                )

            VStack(
                alignment: .leading,
                spacing: 4
            ) {

                Text(title)
                    .font(
                        .system(
                            size: 15,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textPrimary
                    )

                Text(text)
                    .font(
                        .system(size: 12)
                    )
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                    )
            }
        }
    }
}


// MARK: - What's New

private extension SettingsView {

    var whatsNewSheet: some View {

        NavigationStack {

            ScrollView {

                VStack(
                    alignment: .leading,
                    spacing: 20
                ) {

                    Text("What's New")
                        .font(
                            .system(
                                size: 28,
                                weight: .bold,
                                design: .rounded
                            )
                        )
                        .foregroundStyle(
                            CartographerTheme.textPrimary
                        )

                    Text("Version 1.0.0")
                        .font(
                            .system(
                                size: 13,
                                weight: .semibold
                            )
                        )
                        .foregroundStyle(
                            CartographerTheme.primary
                        )

                    whatsNewItem(
                        icon: "map.fill",
                        title: "Custom Maps",
                        text: "Create and organize your own maps."
                    )

                    whatsNewItem(
                        icon: "mappin",
                        title: "Saved Places",
                        text: "Add locations with categories, notes and coordinates."
                    )

                    whatsNewItem(
                        icon: "point.topleft.down.curvedto.point.bottomright.up",
                        title: "Custom Routes",
                        text: "Create routes with multiple waypoints."
                    )

                    whatsNewItem(
                        icon: "slider.horizontal.3",
                        title: "Personalized Settings",
                        text: "Customize appearance, maps, notifications and more."
                    )
                }
                .padding(24)
            }
            .background(
                CartographerTheme.background
                    .ignoresSafeArea()
            )
            .navigationTitle("What's New")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {

                ToolbarItem(
                    placement: .topBarTrailing
                ) {

                    Button("Done") {
                        showWhatsNew = false
                    }
                    .foregroundStyle(
                        CartographerTheme.primary
                    )
                }
            }
        }
    }

    func whatsNewItem(
        icon: String,
        title: String,
        text: String
    ) -> some View {

        HStack(
            alignment: .top,
            spacing: 14
        ) {

            Image(systemName: icon)
                .font(
                    .system(
                        size: 18,
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.primary
                )
                .frame(width: 30)

            VStack(
                alignment: .leading,
                spacing: 4
            ) {

                Text(title)
                    .font(
                        .system(
                            size: 15,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textPrimary
                    )

                Text(text)
                    .font(.system(size: 12))
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                    )
            }
        }
    }
}


// MARK: - Information Sheet

private extension SettingsView {

    func informationSheet(
        title: String,
        text: String
    ) -> some View {

        NavigationStack {

            ScrollView {

                Text(text)
                    .font(
                        .system(
                            size: 14,
                            weight: .regular
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textPrimary
                    )
                    .frame(
                        maxWidth: .infinity,
                        alignment: .leading
                    )
                    .padding(24)
            }
            .background(
                CartographerTheme.background
                    .ignoresSafeArea()
            )
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    var privacyText: String {

        """
        Cartographer stores your maps, places and routes locally on your device using SwiftData.

        Location information is used to display your position and help you create map annotations and routes when those features are enabled.

        Cartographer does not require an account to create and manage your local maps.

        You can delete all locally stored Cartographer data at any time using Clear All Data.

        Notification preferences are controlled by you and can also be changed from the iOS Settings app.

        This screen is provided as an in-app privacy summary. Replace this text with your final legal privacy policy before publishing the application.
        """
    }

    var termsText: String {

        """
        By using Cartographer, you agree to use the application responsibly.

        Maps, routes and places created in Cartographer are user-generated content stored on your device.

        Cartographer provides mapping and route-planning functionality for informational and planning purposes. Always verify important navigation information before relying on it in real-world situations.

        Features may change as the application is updated.

        This screen contains a general application summary and is not a substitute for final legal terms prepared for your published application.
        """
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
