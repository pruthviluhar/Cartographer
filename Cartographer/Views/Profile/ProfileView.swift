//
//  ProfileView.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 30/08/26.
//

import SwiftUI
import SwiftData

struct ProfileView: View {

    // MARK: - SwiftData

    @Query(sort: \MapModel.name)
    private var maps: [MapModel]

    @Query(sort: \PlaceModel.name)
    private var places: [PlaceModel]

    @Query(sort: \RouteModel.createdAt, order: .reverse)
    private var routes: [RouteModel]

    // MARK: - Navigation State

    @State private var selectedMap: MapModel?
    @State private var showAbout = false
    @State private var showAllMaps = false
    @State private var showSettings = false

    var body: some View {

        ScrollView {

            VStack(spacing: 24) {

                profileHeader

                statisticsSection

                collectionSection

                favoritesSection

                pinnedSection

                aboutSection

                versionSection
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 30)
        }
        .background(
            CartographerTheme.background
                .ignoresSafeArea()
        )
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.large)

        // MARK: - Map Navigation

        .navigationDestination(item: $selectedMap) { map in
            MapView(
                map: map,
                focusedRoute: nil
            )
        }

        // MARK: - About Sheet

        .sheet(isPresented: $showAbout) {
            aboutSheet
        }

        // MARK: - Settings Sheet

        .sheet(isPresented: $showSettings) {
            NavigationStack {
                SettingsView()
            }
        }

        // MARK: - All Maps Sheet

        .sheet(isPresented: $showAllMaps) {
            allMapsSheet
        }
    }
}

// MARK: - Profile Header

private extension ProfileView {

    var profileHeader: some View {

        VStack(spacing: 14) {

            // Profile Image

            ZStack {

                Circle()
                    .fill(
                        CartographerTheme.primaryGradient
                    )
                    .frame(
                        width: 96,
                        height: 96
                    )

                Image("ProfilePhoto")
                    .resizable()
                    .scaledToFill()
                    .frame(
                        width: 88,
                        height: 88
                    )
                    .clipShape(Circle())
                    .overlay {

                        Circle()
                            .stroke(
                                .white.opacity(0.9),
                                lineWidth: 3
                            )
                    }
            }

            VStack(spacing: 4) {

                Text("Pruthvi")
                    .font(
                        .system(
                            size: 25,
                            weight: .bold
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textPrimary
                    )

                Text("Map enthusiast & explorer")
                    .font(.system(size: 14))
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                    )
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 4)
    }
}

// MARK: - Statistics

private extension ProfileView {

    var statisticsSection: some View {

        HStack(spacing: 0) {

            statisticItem(
                value: maps.count,
                title: "Maps",
                icon: "map.fill"
            )

            Divider()
                .frame(height: 42)

            statisticItem(
                value: places.count,
                title: "Places",
                icon: "mappin.circle.fill"
            )

            Divider()
                .frame(height: 42)

            statisticItem(
                value: routes.count,
                title: "Routes",
                icon: "point.topleft.down.to.point.bottomright.curvepath"
            )
        }
        .padding(.vertical, 18)
        .background {

            RoundedRectangle(
                cornerRadius: 20,
                style: .continuous
            )
            .fill(
                CartographerTheme.primary.opacity(0.07)
            )
            .overlay {

                RoundedRectangle(
                    cornerRadius: 20,
                    style: .continuous
                )
                .stroke(
                    CartographerTheme.primary.opacity(0.10),
                    lineWidth: 1
                )
            }
        }
    }

    func statisticItem(
        value: Int,
        title: String,
        icon: String
    ) -> some View {

        VStack(spacing: 6) {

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

            Text("\(value)")
                .font(
                    .system(
                        size: 21,
                        weight: .bold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )

            Text(title)
                .font(.system(size: 12))
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Collection

private extension ProfileView {

    var collectionSection: some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionTitle(
                title: "Your Collection",
                icon: "square.stack.3d.up.fill"
            )

            VStack(spacing: 0) {

                Button {

                    showAllMaps = true

                } label: {

                    profileNavigationRow(
                        icon: "map.fill",
                        title: "All Maps",
                        value: maps.count
                    )
                }
                .buttonStyle(.plain)

                Divider()
                    .padding(.leading, 62)

                profileNavigationRow(
                    icon: "mappin.circle.fill",
                    title: "Saved Places",
                    value: places.count
                )

                Divider()
                    .padding(.leading, 62)

                profileNavigationRow(
                    icon: "point.topleft.down.to.point.bottomright.curvepath",
                    title: "Saved Routes",
                    value: routes.count
                )
            }
            .background {

                roundedCard
            }
        }
    }
}

// MARK: - Favorites

private extension ProfileView {

    var favoritesSection: some View {

        let favoriteMaps = maps.filter {
            $0.isFavorite
        }

        return VStack(
            alignment: .leading,
            spacing: 12
        ) {

            sectionTitle(
                title: "Favorites",
                icon: "heart.fill"
            )

            if favoriteMaps.isEmpty {

                emptyCollectionCard(
                    icon: "heart",
                    title: "No Favorite Maps",
                    message: "Maps you mark as favorite will appear here."
                )

            } else {

                VStack(spacing: 10) {

                    ForEach(
                        Array(favoriteMaps.prefix(3))
                    ) { map in

                        mapRow(map)
                    }
                }
            }
        }
    }
}

// MARK: - Pinned

private extension ProfileView {

    var pinnedSection: some View {

        let pinnedMaps = maps.filter {
            $0.isPinned
        }

        return VStack(
            alignment: .leading,
            spacing: 12
        ) {

            sectionTitle(
                title: "Pinned Maps",
                icon: "pin.fill"
            )

            if pinnedMaps.isEmpty {

                emptyCollectionCard(
                    icon: "pin",
                    title: "No Pinned Maps",
                    message: "Pin important maps for quick access."
                )

            } else {

                VStack(spacing: 10) {

                    ForEach(
                        Array(pinnedMaps.prefix(3))
                    ) { map in

                        mapRow(map)
                    }
                }
            }
        }
    }
}

// MARK: - About & Settings

private extension ProfileView {

    var aboutSection: some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionTitle(
                title: "More",
                icon: "ellipsis.circle.fill"
            )

            VStack(spacing: 0) {

                // About Cartographer

                Button {

                    showAbout = true

                } label: {

                    profileActionRow(
                        icon: "info.circle.fill",
                        title: "About Cartographer"
                    )
                }
                .buttonStyle(.plain)

                Divider()
                    .padding(.leading, 62)

                // Settings

                Button {

                    showSettings = true

                } label: {

                    profileActionRow(
                        icon: "gearshape.fill",
                        title: "Settings"
                    )
                }
                .buttonStyle(.plain)
            }
            .background {

                roundedCard
            }
        }
    }

    func profileActionRow(
        icon: String,
        title: String
    ) -> some View {

        HStack(spacing: 14) {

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
                .frame(
                    width: 32,
                    height: 32
                )
                .background {

                    RoundedRectangle(
                        cornerRadius: 9,
                        style: .continuous
                    )
                    .fill(
                        CartographerTheme.primary.opacity(0.10)
                    )
                }

            Text(title)
                .font(
                    .system(
                        size: 16,
                        weight: .medium
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )

            Spacer()

            Image(systemName: "chevron.right")
                .font(
                    .system(
                        size: 12,
                        weight: .bold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
        }
        .padding(.horizontal, 16)
        .frame(height: 58)
        .contentShape(Rectangle())
    }
}

// MARK: - Version

private extension ProfileView {

    var versionSection: some View {

        VStack(spacing: 5) {

            Image(systemName: "map.fill")
                .font(.system(size: 22))
                .foregroundStyle(
                    CartographerTheme.primary
                )

            Text("Cartographer")
                .font(
                    .system(
                        size: 14,
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )

            Text("Version \(appVersion)")
                .font(.system(size: 12))
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 2)
    }

    var appVersion: String {

        Bundle.main.object(
            forInfoDictionaryKey:
                "CFBundleShortVersionString"
        ) as? String ?? "1.0"
    }
}

// MARK: - Reusable Rows

private extension ProfileView {

    func profileNavigationRow(
        icon: String,
        title: String,
        value: Int
    ) -> some View {

        HStack(spacing: 14) {

            profileIcon(icon)

            Text(title)
                .font(
                    .system(
                        size: 16,
                        weight: .medium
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
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )

            Image(systemName: "chevron.right")
                .font(
                    .system(
                        size: 12,
                        weight: .bold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
        }
        .padding(.horizontal, 16)
        .frame(height: 58)
        .contentShape(Rectangle())
    }

    func profileIcon(
        _ icon: String
    ) -> some View {

        Image(systemName: icon)
            .font(
                .system(
                    size: 15,
                    weight: .semibold
                )
            )
            .foregroundStyle(
                CartographerTheme.primary
            )
            .frame(
                width: 32,
                height: 32
            )
            .background {

                RoundedRectangle(
                    cornerRadius: 9,
                    style: .continuous
                )
                .fill(
                    CartographerTheme.primary.opacity(0.10)
                )
            }
    }

    var roundedCard: some View {

        RoundedRectangle(
            cornerRadius: 18,
            style: .continuous
        )
        .fill(
            CartographerTheme.background.opacity(0.85)
        )
        .overlay {

            RoundedRectangle(
                cornerRadius: 18,
                style: .continuous
            )
            .stroke(
                Color.primary.opacity(0.06),
                lineWidth: 1
            )
        }
    }

    func sectionTitle(
        title: String,
        icon: String
    ) -> some View {

        HStack(spacing: 8) {

            Image(systemName: icon)
                .font(
                    .system(
                        size: 13,
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.primary
                )

            Text(title.uppercased())
                .font(
                    .system(
                        size: 12,
                        weight: .bold
                    )
                )
                .tracking(0.8)
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
        }
        .padding(.leading, 4)
    }
}

// MARK: - Map Row

private extension ProfileView {

    func mapRow(
        _ map: MapModel
    ) -> some View {

        Button {

            selectedMap = map

        } label: {

            HStack(spacing: 12) {

                // Thumbnail

                ZStack {

                    if !map.thumbnailName.isEmpty {

                        Image(map.thumbnailName)
                            .resizable()
                            .scaledToFill()

                    } else {

                        Image(systemName: "map.fill")
                            .font(.system(size: 20))
                            .foregroundStyle(
                                CartographerTheme.primary
                            )
                    }
                }
                .frame(
                    width: 58,
                    height: 58
                )
                .background(
                    CartographerTheme.primary.opacity(0.08)
                )
                .clipShape(
                    RoundedRectangle(
                        cornerRadius: 13,
                        style: .continuous
                    )
                )

                VStack(
                    alignment: .leading,
                    spacing: 4
                ) {

                    Text(map.name)
                        .font(
                            .system(
                                size: 16,
                                weight: .semibold
                            )
                        )
                        .foregroundStyle(
                            CartographerTheme.textPrimary
                        )
                        .lineLimit(1)

                    HStack(spacing: 10) {

                        Label(
                            "\(map.placeCount)",
                            systemImage: "mappin"
                        )

                        Label(
                            "\(map.routeCount)",
                            systemImage: "point.topleft.down.to.point.bottomright.curvepath"
                        )
                    }
                    .font(.system(size: 11))
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                    )
                }

                Spacer()

                if map.isPinned {

                    Image(systemName: "pin.fill")
                        .font(
                            .system(
                                size: 13,
                                weight: .semibold
                            )
                        )
                        .foregroundStyle(
                            CartographerTheme.primary
                        )
                }

                if map.isFavorite {

                    Image(systemName: "heart.fill")
                        .font(
                            .system(
                                size: 13,
                                weight: .semibold
                            )
                        )
                        .foregroundStyle(.red)
                }

                Image(systemName: "chevron.right")
                    .font(
                        .system(
                            size: 12,
                            weight: .bold
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                    )
            }
            .padding(12)
            .background {

                RoundedRectangle(
                    cornerRadius: 18,
                    style: .continuous
                )
                .fill(
                    CartographerTheme.background.opacity(0.85)
                )
                .overlay {

                    RoundedRectangle(
                        cornerRadius: 18,
                        style: .continuous
                    )
                    .stroke(
                        Color.primary.opacity(0.06),
                        lineWidth: 1
                    )
                }
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Empty Collection

private extension ProfileView {

    func emptyCollectionCard(
        icon: String,
        title: String,
        message: String
    ) -> some View {

        VStack(spacing: 10) {

            Image(systemName: icon)
                .font(.system(size: 26))
                .foregroundStyle(
                    CartographerTheme.primary.opacity(0.75)
                )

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

            Text(message)
                .font(.system(size: 13))
                .multilineTextAlignment(.center)
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
                .padding(.horizontal, 20)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background {

            RoundedRectangle(
                cornerRadius: 18,
                style: .continuous
            )
            .fill(
                CartographerTheme.background.opacity(0.85)
            )
            .overlay {

                RoundedRectangle(
                    cornerRadius: 18,
                    style: .continuous
                )
                .stroke(
                    Color.primary.opacity(0.06),
                    lineWidth: 1
                )
            }
        }
    }
}

// MARK: - About Sheet

private extension ProfileView {

    var aboutSheet: some View {

        NavigationStack {

            ScrollView {

                VStack(spacing: 24) {

                    Image(systemName: "map.fill")
                        .font(
                            .system(size: 54)
                        )
                        .foregroundStyle(
                            CartographerTheme.primary
                        )
                        .padding(.top, 30)

                    Text("Cartographer")
                        .font(
                            .system(
                                size: 28,
                                weight: .bold
                            )
                        )
                        .foregroundStyle(
                            CartographerTheme.textPrimary
                        )

                    Text(
                        "Create, organize and explore your personal maps, places and routes."
                    )
                    .font(.system(size: 16))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                    )
                    .padding(.horizontal, 20)

                    VStack(spacing: 12) {

                        aboutInfoRow(
                            title: "Version",
                            value: appVersion
                        )

                        aboutInfoRow(
                            title: "Platform",
                            value: "iOS"
                        )

                        aboutInfoRow(
                            title: "Built With",
                            value: "SwiftUI • SwiftData • MapKit"
                        )
                    }
                    .padding(18)
                    .background {

                        RoundedRectangle(
                            cornerRadius: 18,
                            style: .continuous
                        )
                        .fill(
                            CartographerTheme.primary.opacity(0.07)
                        )
                    }
                }
                .padding(20)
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
                }
            }
        }
        .presentationDetents([
            .medium,
            .large
        ])
        .presentationDragIndicator(.visible)
    }

    func aboutInfoRow(
        title: String,
        value: String
    ) -> some View {

        HStack {

            Text(title)
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )

            Spacer()

            Text(value)
                .fontWeight(.semibold)
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )
        }
        .font(.system(size: 14))
    }
}

// MARK: - All Maps Sheet

private extension ProfileView {

    var allMapsSheet: some View {

        NavigationStack {

            ScrollView {

                LazyVStack(spacing: 12) {

                    if maps.isEmpty {

                        emptyCollectionCard(
                            icon: "map",
                            title: "No Maps Yet",
                            message: "Create your first map to see it here."
                        )

                    } else {

                        ForEach(maps) { map in

                            mapRow(map)
                        }
                    }
                }
                .padding(20)
            }
            .background(
                CartographerTheme.background
                    .ignoresSafeArea()
            )
            .navigationTitle("All Maps")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {

                ToolbarItem(
                    placement: .topBarTrailing
                ) {

                    Button("Done") {

                        showAllMaps = false
                    }
                }
            }
        }
        .presentationDragIndicator(.visible)
    }
}

// MARK: - Preview

#Preview {

    NavigationStack {

        ProfileView()
    }
    .modelContainer(
        for: [
            MapModel.self,
            PlaceModel.self,
            RouteModel.self,
            RoutePointModel.self
        ],
        inMemory: true
    )
}
