//
//  HomeView.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 30/08/26.
//

import SwiftUI
import SwiftData
import UIKit

struct HomeView: View {
    @EnvironmentObject private var auth: AuthenticationViewModel

    // MARK: - Environment

    @Environment(\.modelContext)
    private var modelContext

    // MARK: - Recent Items

    @ObservedObject
    private var recentItems =
        RecentItemsManager.shared

    // MARK: - Maps

    @Query(sort: \MapModel.name)
    private var maps: [MapModel]

    // MARK: - Places

    @Query(sort: \PlaceModel.name)
    private var places: [PlaceModel]

    // MARK: - State

    @State private var searchText = ""
    @State private var showCreateMap = false
    @State private var showAllMaps = false

    @State private var showDeleteAlert = false
    @State private var mapToDelete: MapModel?

    // MARK: - Profile Action

    var onProfileTap: (() -> Void)? = nil

    // MARK: - Categories

    private let categories = [
        "Food",
        "Coffee",
        "Hotel",
        "Nature",
        "Temple",
        "Shopping",
        "Travel",
        "Work",
        "Other"
    ]

    // MARK: - Filtered Maps

    private var filteredMaps: [MapModel] {

        let query = searchText
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            )

        if query.isEmpty {
            return maps
        }

        return maps.filter {
            $0.name.localizedCaseInsensitiveContains(query)
        }
    }

    // MARK: - Filtered Places

    private var filteredPlaces: [PlaceModel] {

        let query = searchText
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            )

        if query.isEmpty {
            return places
        }

        return places.filter {

            $0.name.localizedCaseInsensitiveContains(query) ||
            $0.category.localizedCaseInsensitiveContains(query) ||
            $0.notes.localizedCaseInsensitiveContains(query)
        }
    }

    // MARK: - Pinned Maps

    private var pinnedMaps: [MapModel] {

        filteredMaps.filter {
            $0.isPinned
        }
    }

    // MARK: - Regular Maps

    private var regularMaps: [MapModel] {

        filteredMaps.filter {
            !$0.isPinned
        }
    }

    // MARK: - Body

    var body: some View {

        ZStack(alignment: .bottomTrailing) {

            CartographerTheme.background
                .ignoresSafeArea()

            ScrollView(
                showsIndicators: false
            ) {

                VStack(
                    alignment: .leading,
                    spacing: 24
                ) {

                    header

                    LibrarySearchBar(text: $searchText)
                        .frame(height: 44)
                        .padding(.horizontal, -8)

                    // MARK: Pinned Maps

                    if !pinnedMaps.isEmpty {

                        pinnedMapsSection
                    }

                    // MARK: Your Maps

                    yourMapsSection

                    // MARK: Places

                    placesByCategorySection

                    Color.clear
                        .frame(height: 100)
                }
                .padding(.horizontal, 20)
                .padding(.top, 18)
            }

            // MARK: Floating Add Button

            addButton
                .padding(.trailing, 20)
                .padding(.bottom, 20)
        }

        // MARK: Create Map

        .sheet(
            isPresented: $showCreateMap
        ) {

            CreateMapView()
                .presentationDetents([
                    .large
                ])
                .presentationDragIndicator(
                    .visible
                )
        }

        // MARK: All Maps Navigation

        .navigationDestination(
            isPresented: $showAllMaps
        ) {

            AllMapsView()
        }

        // MARK: Delete Alert

        .alert(
            "Delete Map?",
            isPresented: $showDeleteAlert
        ) {

            Button(
                "Cancel",
                role: .cancel
            ) {

                mapToDelete = nil
            }

            Button(
                "Delete",
                role: .destructive
            ) {

                deleteSelectedMap()
            }

        } message: {

            if let map = mapToDelete {

                Text(
                    "Are you sure you want to delete \"\(map.name)\"? This will permanently delete the map and all places and routes inside it."
                )

            } else {

                Text(
                    "This will permanently delete the map and all places and routes inside it."
                )
            }
        }

        .toolbar(.hidden, for: .navigationBar)
    }
}

// MARK: - Header

private extension HomeView {

    var header: some View {

        HStack {

            VStack(
                alignment: .leading,
                spacing: 4
            ) {

                Text("Welcome,")
                    .font(
                        .system(
                            size: 13,
                            weight: .medium
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                    )

                HStack(spacing: 5) {

                    Text(auth.displayName).lineLimit(1)
                        .font(
                            .system(
                                size: 24,
                                weight: .bold,
                                design: .rounded
                            )
                        )
                        .foregroundStyle(
                            CartographerTheme.textPrimary
                        )

                    Text("👋")
                        .font(
                            .system(size: 20)
                        )
                }

                Text(
                    "Ready for a new adventure?"
                )
                .font(
                    .system(
                        size: 12
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
            }

            Spacer()

            Button {

                onProfileTap?()

            } label: {

                ProfileAvatar(emoji: auth.profileEmoji, photo: auth.profilePhoto, size: 46)
                    .accessibilityLabel("Open profile")
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - Search Bar

private struct LibrarySearchBar: UIViewRepresentable {
    @Binding var text: String

    func makeCoordinator() -> Coordinator { Coordinator(text: $text) }

    func makeUIView(context: Context) -> UISearchBar {
        let bar = UISearchBar()
        bar.searchBarStyle = .minimal
        bar.placeholder = "Search maps and places"
        bar.delegate = context.coordinator
        bar.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return bar
    }

    func updateUIView(_ bar: UISearchBar, context: Context) {
        if bar.text != text { bar.text = text }
    }

    final class Coordinator: NSObject, UISearchBarDelegate {
        @Binding var text: String
        init(text: Binding<String>) { _text = text }

        func searchBar(_ searchBar: UISearchBar, textDidChange value: String) { text = value }
        func searchBarSearchButtonClicked(_ searchBar: UISearchBar) { searchBar.resignFirstResponder() }
        func searchBarTextDidBeginEditing(_ searchBar: UISearchBar) {
            searchBar.setShowsCancelButton(true, animated: true)
        }
        func searchBarTextDidEndEditing(_ searchBar: UISearchBar) {
            searchBar.setShowsCancelButton(false, animated: true)
        }
        func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
            text = ""
            searchBar.resignFirstResponder()
        }
    }
}

// MARK: - Pinned Maps

private extension HomeView {

    var pinnedMapsSection: some View {

        VStack(
            alignment: .leading,
            spacing: 12
        ) {

            HStack {

                Text("Pinned Maps")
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

                Spacer()

                if pinnedMaps.count > 1 {

                    Text(
                        "\(pinnedMaps.count) Maps"
                    )
                    .font(
                        .system(
                            size: 12,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.primary
                    )
                }
            }

            ScrollView(
                .horizontal,
                showsIndicators: false
            ) {

                LazyHStack(
                    spacing: 14
                ) {

                    ForEach(
                        pinnedMaps
                    ) { map in

                        pinnedMapCard(
                            map: map
                        )
                    }
                }
            }
            .scrollClipDisabled()
        }
    }

    func pinnedMapCard(
        map: MapModel
    ) -> some View {

        NavigationLink {

            MapView(
                map: map,
                focusedRoute: nil
            )
            .onAppear {

                recentItems.recordMap(map)
            }

        } label: {

            ZStack(
                alignment: .bottomLeading
            ) {

                mapThumbnail(
                    map: map
                )
                .frame(
                    width: 320,
                    height: 170
                )

                LinearGradient(
                    colors: [
                        .clear,
                        .black.opacity(0.85)
                    ],
                    startPoint: .center,
                    endPoint: .bottom
                )

                VStack(
                    alignment: .leading,
                    spacing: 6
                ) {

                    Spacer()

                    Text(map.name)
                        .font(
                            .system(
                                size: 19,
                                weight: .bold,
                                design: .rounded
                            )
                        )
                        .foregroundStyle(.white)
                        .lineLimit(1)

                    HStack(spacing: 8) {

                        Label(
                            "\(map.places.count) Places",
                            systemImage: "mappin"
                        )

                        Text("•")

                        Label(
                            "\(map.routes.count) Routes",
                            systemImage:
                                "point.topleft.down.curvedto.point.bottomright.up"
                        )
                    }
                    .font(
                        .system(
                            size: 11,
                            weight: .medium
                        )
                    )
                    .foregroundStyle(
                        .white.opacity(0.92)
                    )
                }
                .padding(16)

                VStack {

                    HStack {

                        Spacer()

                        Button {

                            toggleFavorite(
                                map: map
                            )

                        } label: {

                            Image(
                                systemName:
                                    map.isFavorite
                                    ? "heart.fill"
                                    : "heart"
                            )
                            .font(
                                .system(
                                    size: 16,
                                    weight: .semibold
                                )
                            )
                            .foregroundStyle(.white)
                            .frame(
                                width: 38,
                                height: 38
                            )
                            .background(
                                .black.opacity(0.25)
                            )
                            .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                    }

                    Spacer()
                }
                .padding(10)
            }
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 20,
                    style: .continuous
                )
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Thumbnail

private extension HomeView {

    @ViewBuilder
    func mapThumbnail(
        map: MapModel
    ) -> some View {

        if map.thumbnailName.hasPrefix("local:") {

            let filename = String(
                map.thumbnailName.dropFirst(
                    "local:".count
                )
            )

            if let image =
                CreateMapLocalImageStorage.image(
                    for: filename
                ) {

                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()

            } else {

                thumbnailFallback
            }

        } else if
            !map.thumbnailName.isEmpty,
            UIImage(
                named: map.thumbnailName
            ) != nil
        {

            Image(map.thumbnailName)
                .resizable()
                .scaledToFill()

        } else {

            thumbnailFallback
        }
    }

    var thumbnailFallback: some View {

        LinearGradient(
            colors: [
                Color.blue.opacity(0.8),
                CartographerTheme.primary,
                Color.purple.opacity(0.8)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Your Maps

private extension HomeView {

    var yourMapsSection: some View {

        VStack(
            alignment: .leading,
            spacing: 12
        ) {

            mapsHeader

            if regularMaps.isEmpty {

                emptyMapsView

            } else {

                LazyVStack(
                    spacing: 10
                ) {

                    ForEach(
                        regularMaps
                    ) { map in

                        mapRow(
                            map: map
                        )
                    }
                }
            }
        }
    }
}

// MARK: - Map Row

private extension HomeView {

    func mapRow(
        map: MapModel
    ) -> some View {

        NavigationLink {

            MapView(
                map: map,
                focusedRoute: nil
            )
            .onAppear {

                recentItems.recordMap(map)
            }

        } label: {

            HStack(spacing: 13) {

                mapThumbnail(
                    map: map
                )
                .frame(
                    width: 54,
                    height: 54
                )
                .clipShape(
                    RoundedRectangle(
                        cornerRadius: 14,
                        style: .continuous
                    )
                )

                VStack(
                    alignment: .leading,
                    spacing: 5
                ) {

                    Text(map.name)
                        .font(
                            .system(
                                size: 14,
                                weight: .semibold,
                                design: .rounded
                            )
                        )
                        .foregroundStyle(
                            CartographerTheme.textPrimary
                        )
                        .lineLimit(1)

                    HStack(spacing: 5) {

                        Text(
                            "\(map.places.count) Places"
                        )

                        if !map.routes.isEmpty {

                            Text("•")

                            Text(
                                "\(map.routes.count) Routes"
                            )
                        }
                    }
                    .font(
                        .system(size: 11)
                    )
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                    )
                }

                Spacer()

                Image(
                    systemName: "chevron.right"
                )
                .font(
                    .system(
                        size: 12,
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
            }
            .padding(11)
            .background {

                CartographerTheme.cardBackground
            }
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 17,
                    style: .continuous
                )
            )
            .overlay {

                RoundedRectangle(
                    cornerRadius: 17,
                    style: .continuous
                )
                .stroke(
                    CartographerTheme.divider,
                    lineWidth: 1
                )
            }
        }
        .buttonStyle(.plain)

        .swipeActions(
            edge: .trailing,
            allowsFullSwipe: false
        ) {

            Button {

                mapToDelete = map
                showDeleteAlert = true

            } label: {

                Label(
                    "Delete",
                    systemImage: "trash.fill"
                )
            }
            .tint(.red)
        }
    }

    func mapIcon(
        for name: String
    ) -> String {

        let name = name.lowercased()

        if name.contains("coffee") {
            return "cup.and.saucer.fill"
        }

        if name.contains("hike") {
            return "figure.hiking"
        }

        if name.contains("dream") {
            return "airplane"
        }

        if name.contains("work") {
            return "briefcase.fill"
        }

        if name.contains("kedarnath") {
            return "mountain.2.fill"
        }

        return "map.fill"
    }
}

// MARK: - Places By Category

private extension HomeView {

    var placesByCategorySection: some View {

        VStack(
            alignment: .leading,
            spacing: 18
        ) {

            if !filteredPlaces.isEmpty {

                HStack {

                    Text(
                        "Places by Category"
                    )
                    .font(
                        .system(
                            size: 17,
                            weight: .bold,
                            design: .rounded
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textPrimary
                    )

                    Spacer()

                    Text(
                        "\(filteredPlaces.count)"
                    )
                    .font(
                        .system(
                            size: 12,
                            weight: .bold
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.primary
                    )
                }

                ForEach(
                    categories,
                    id: \.self
                ) { category in

                    let categoryPlaces =
                        placesForCategory(
                            category
                        )

                    if !categoryPlaces.isEmpty {

                        categorySection(
                            category: category,
                            places: categoryPlaces
                        )
                    }
                }
            }
        }
    }

    func placesForCategory(
        _ category: String
    ) -> [PlaceModel] {

        filteredPlaces.filter {

            $0.category
                .trimmingCharacters(
                    in: .whitespacesAndNewlines
                )
                .localizedCaseInsensitiveCompare(
                    category
                ) == .orderedSame
        }
    }

    func categorySection(
        category: String,
        places: [PlaceModel]
    ) -> some View {

        VStack(
            alignment: .leading,
            spacing: 10
        ) {

            HStack(spacing: 8) {

                Image(
                    systemName:
                        categoryIcon(category)
                )
                .font(
                    .system(
                        size: 13,
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    categoryColor(category)
                )
                .frame(
                    width: 30,
                    height: 30
                )
                .background {

                    categoryColor(category)
                        .opacity(0.12)
                }
                .clipShape(Circle())

                Text(category)
                    .font(
                        .system(
                            size: 14,
                            weight: .bold,
                            design: .rounded
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textPrimary
                    )

                Text(
                    "\(places.count)"
                )
                .font(
                    .system(
                        size: 11,
                        weight: .medium
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )

                Spacer()
            }

            ScrollView(
                .horizontal,
                showsIndicators: false
            ) {

                HStack(spacing: 12) {

                    ForEach(
                        places
                    ) { place in

                        NavigationLink {

                            PlaceDetailView(
                                place: place
                            )
                            .onAppear {

                                recentItems.recordPlace(place)
                            }

                        } label: {

                            placeCard(
                                place: place,
                                category: category
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

// MARK: - Place Card

private extension HomeView {

    func placeCard(
        place: PlaceModel,
        category: String
    ) -> some View {

        VStack(
            alignment: .leading,
            spacing: 10
        ) {

            ZStack {

                RoundedRectangle(
                    cornerRadius: 16,
                    style: .continuous
                )
                .fill(
                    categoryColor(category)
                        .opacity(0.12)
                )

                Image(
                    systemName:
                        categoryIcon(category)
                )
                .font(
                    .system(
                        size: 27,
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    categoryColor(category)
                )
            }
            .frame(
                width: 150,
                height: 92
            )

            Text(place.name)
                .font(
                    .system(
                        size: 14,
                        weight: .semibold,
                        design: .rounded
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )
                .lineLimit(1)

            HStack(spacing: 4) {

                Image(
                    systemName: "map"
                )
                .font(
                    .system(size: 9)
                )

                Text(
                    place.map?.name ?? "Saved Place"
                )
                .lineLimit(1)
            }
            .font(
                .system(size: 10)
            )
            .foregroundStyle(
                CartographerTheme.textSecondary
            )
        }
        .frame(width: 150)
        .padding(10)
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

// MARK: - Category Icons

private extension HomeView {

    func categoryIcon(
        _ category: String
    ) -> String {

        switch category.lowercased() {

        case "food":
            return "fork.knife"

        case "coffee":
            return "cup.and.saucer.fill"

        case "hotel":
            return "bed.double.fill"

        case "nature":
            return "leaf.fill"

        case "temple":
            return "building.columns.fill"

        case "shopping":
            return "bag.fill"

        case "travel":
            return "airplane"

        case "work":
            return "briefcase.fill"

        default:
            return "mappin.circle.fill"
        }
    }

    func categoryColor(
        _ category: String
    ) -> Color {

        switch category.lowercased() {

        case "food":
            return .orange

        case "coffee":
            return .brown

        case "hotel":
            return .purple

        case "nature":
            return .green

        case "temple":
            return .yellow

        case "shopping":
            return .pink

        case "travel":
            return .blue

        case "work":
            return .indigo

        default:
            return CartographerTheme.primary
        }
    }
}

// MARK: - Section Header

private extension HomeView {

    var mapsHeader: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                mapsTitle.fixedSize()
                Spacer(minLength: 4)
                mapsActions.fixedSize()
            }
            VStack(alignment: .leading, spacing: 4) {
                mapsTitle
                mapsActions
            }
        }
    }

    var mapsTitle: some View {
        Text("Your Maps")
            .font(.system(size: 16, weight: .bold, design: .rounded))
            .foregroundStyle(CartographerTheme.textPrimary)
    }

    var mapsActions: some View {
        HStack(spacing: 16) {
            ImportMapButton()
                .labelStyle(.titleAndIcon)
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
                .controlSize(.small)
                .tint(CartographerTheme.primary)

            if !maps.isEmpty {
                Button("See All") { showAllMaps = true }
                    .buttonStyle(.plain)
                    .foregroundStyle(CartographerTheme.primary)
            }
        }
        .font(.subheadline.weight(.semibold))
    }
}

// MARK: - Empty Maps

private extension HomeView {

    var emptyMapsView: some View {

        VStack(spacing: 10) {

            Image(
                systemName: "map"
            )
            .font(
                .system(size: 28)
            )
            .foregroundStyle(
                CartographerTheme.primary
            )

            Text(
                searchText.isEmpty
                ? "No maps yet"
                : "No maps found"
            )
            .font(
                .system(
                    size: 14,
                    weight: .semibold
                )
            )
            .foregroundStyle(
                CartographerTheme.textPrimary
            )

            Text(
                "Create your first map to get started."
            )
            .font(
                .system(size: 12)
            )
            .foregroundStyle(
                CartographerTheme.textSecondary
            )
        }
        .frame(
            maxWidth: .infinity
        )
        .padding(.vertical, 30)
    }
}

// MARK: - Floating Button

private extension HomeView {

    var addButton: some View {

        Button {

            showCreateMap = true

        } label: {

            Image(
                systemName: "plus"
            )
            .font(
                .system(
                    size: 21,
                    weight: .bold
                )
            )
            .foregroundStyle(.white)
            .frame(
                width: 56,
                height: 56
            )
            .background(
                CartographerTheme.primaryGradient
            )
            .clipShape(Circle())
            .shadow(
                color:
                    CartographerTheme.primary
                    .opacity(0.30),
                radius: 12,
                y: 6
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Favorite

private extension HomeView {

    func toggleFavorite(
        map: MapModel
    ) {

        map.isFavorite.toggle()

        do {

            try modelContext.saveReporting(.favorite(.map, map.name, map.isFavorite))

        } catch {
            modelContext.rollback()
            print(
                "❌ Failed to update favorite: \(error)"
            )
        }
    }
}

// MARK: - Delete Map

private extension HomeView {

    func deleteSelectedMap() {

        guard let map = mapToDelete else {
            return
        }

        let children = map.places.map(\.id)
        let thumbnail = map.localThumbnail
        let mapID = map.id

        let deletedName = map.name
        modelContext.delete(map)

        do {

            try modelContext.saveReporting(.deleted(.map, deletedName))
            recentItems.removeMap(mapID)
            for id in children { recentItems.removePlace(id) }
            if let thumbnail { try? FileManager.default.removeItem(at: thumbnail) }

            print(
                "🗑️ Deleted map: \(mapID)"
            )

        } catch {
            modelContext.rollback()

            print(
                "❌ Failed to delete map: \(error)"
            )
        }

        mapToDelete = nil
    }
}

// MARK: - Preview

#Preview("Home") {

    NavigationStack {

        HomeView()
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
