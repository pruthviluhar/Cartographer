//
//  AllMapsView.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 24/09/26.
//

import SwiftUI
import SwiftData
import UIKit

struct AllMapsView: View {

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

    // MARK: - State

    @State private var searchText = ""
    @State private var showCreateMap = false

    @State private var showDeleteAlert = false
    @State private var mapToDelete: MapModel?

    @State private var showSortMenu = false
    @State private var sortOption: SortOption = .name

    // MARK: - Sort Options

    private enum SortOption: String, CaseIterable, Identifiable {

        case name = "Name"
        case newest = "Newest"
        case oldest = "Oldest"
        case favorites = "Favorites"
        case pinned = "Pinned"

        var id: String {
            rawValue
        }

        var icon: String {

            switch self {

            case .name:
                return "textformat"

            case .newest:
                return "arrow.down.circle"

            case .oldest:
                return "arrow.up.circle"

            case .favorites:
                return "heart.fill"

            case .pinned:
                return "pin.fill"
            }
        }
    }

    // MARK: - Filtered Maps

    private var filteredMaps: [MapModel] {

        let query = searchText
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            )

        let result: [MapModel]

        if query.isEmpty {

            result = maps

        } else {

            result = maps.filter {

                $0.name.localizedCaseInsensitiveContains(
                    query
                )
            }
        }

        return sortedMaps(result)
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
                    spacing: 18
                ) {

                    header

                    searchBar

                    if maps.isEmpty {

                        emptyState

                    } else if filteredMaps.isEmpty {

                        noSearchResults

                    } else {

                        mapCountHeader

                        LazyVStack(
                            spacing: 11
                        ) {

                            ForEach(
                                filteredMaps
                            ) { map in

                                mapRow(
                                    map: map
                                )
                            }
                        }
                    }

                    Color.clear
                        .frame(height: 90)
                }
                .padding(.horizontal, 20)
                .padding(.top, 18)
            }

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
    }
}

// MARK: - Header

private extension AllMapsView {

    var header: some View {

        HStack {

            VStack(
                alignment: .leading,
                spacing: 4
            ) {

                Text("Your Collection")
                    .font(
                        .system(
                            size: 12,
                            weight: .medium
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                    )

                Text("All Maps")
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
                    "\(maps.count) \(maps.count == 1 ? "map" : "maps") saved"
                )
                .font(
                    .system(size: 12)
                )
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
            }

            Spacer()

            Menu {

                ForEach(
                    SortOption.allCases
                ) { option in

                    Button {

                        sortOption = option

                    } label: {

                        Label(
                            option.rawValue,
                            systemImage:
                                sortOption == option
                                ? "checkmark"
                                : option.icon
                        )
                    }
                }

            } label: {

                Image(
                    systemName: "arrow.up.arrow.down"
                )
                .font(
                    .system(
                        size: 15,
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )
                .frame(
                    width: 42,
                    height: 42
                )
                .background {

                    CartographerTheme.cardBackground
                }
                .clipShape(Circle())
                .overlay {

                    Circle()
                        .stroke(
                            CartographerTheme.divider,
                            lineWidth: 1
                        )
                }
            }
        }
    }
}

// MARK: - Search Bar

private extension AllMapsView {

    var searchBar: some View {

        HStack(spacing: 11) {

            Image(
                systemName: "magnifyingglass"
            )
            .foregroundStyle(
                CartographerTheme.textSecondary
            )

            TextField(
                "Search maps...",
                text: $searchText
            )
            .font(
                .system(size: 14)
            )
            .foregroundStyle(
                CartographerTheme.textPrimary
            )

            if !searchText.isEmpty {

                Button {

                    searchText = ""

                } label: {

                    Image(
                        systemName:
                            "xmark.circle.fill"
                    )
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 15)
        .frame(height: 48)
        .background {

            CartographerTheme.cardBackground
        }
        .clipShape(
            RoundedRectangle(
                cornerRadius: 16,
                style: .continuous
            )
        )
        .overlay {

            RoundedRectangle(
                cornerRadius: 16,
                style: .continuous
            )
            .stroke(
                CartographerTheme.divider,
                lineWidth: 1
            )
        }
    }
}

// MARK: - Map Count Header

private extension AllMapsView {

    var mapCountHeader: some View {

        HStack {

            Text(
                searchText.isEmpty
                ? "All Maps"
                : "Search Results"
            )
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

            Text(
                "\(filteredMaps.count)"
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
            .padding(
                .horizontal,
                10
            )
            .padding(
                .vertical,
                6
            )
            .background {

                CartographerTheme.primary
                    .opacity(0.10)
            }
            .clipShape(Capsule())
        }
    }
}

// MARK: - Map Row

private extension AllMapsView {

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

                // MARK: Thumbnail

                mapThumbnail(
                    map: map
                )
                .frame(
                    width: 68,
                    height: 68
                )
                .clipShape(
                    RoundedRectangle(
                        cornerRadius: 16,
                        style: .continuous
                    )
                )

                // MARK: Information

                VStack(
                    alignment: .leading,
                    spacing: 6
                ) {

                    HStack(spacing: 6) {

                        Text(map.name)
                            .font(
                                .system(
                                    size: 15,
                                    weight: .semibold,
                                    design: .rounded
                                )
                            )
                            .foregroundStyle(
                                CartographerTheme.textPrimary
                            )
                            .lineLimit(1)

                        if map.isPinned {

                            Image(
                                systemName: "pin.fill"
                            )
                            .font(
                                .system(size: 9)
                            )
                            .foregroundStyle(
                                CartographerTheme.primary
                            )
                        }

                        if map.isFavorite {

                            Image(
                                systemName: "heart.fill"
                            )
                            .font(
                                .system(size: 9)
                            )
                            .foregroundStyle(.pink)
                        }
                    }

                    HStack(spacing: 6) {

                        Label(
                            "\(map.places.count)",
                            systemImage: "mappin"
                        )

                        Text("Places")

                        Text("•")

                        Label(
                            "\(map.routes.count)",
                            systemImage:
                                "point.topleft.down.curvedto.point.bottomright.up"
                        )

                        Text("Routes")
                    }
                    .font(
                        .system(size: 10)
                    )
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                    )

                    Text(
                        map.createdAt,
                        style: .date
                    )
                    .font(
                        .system(size: 10)
                    )
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                    )
                }

                Spacer()

                // MARK: Chevron

                Image(
                    systemName: "chevron.right"
                )
                .font(
                    .system(
                        size: 11,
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
        .buttonStyle(.plain)

        // MARK: Swipe Actions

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

        .swipeActions(
            edge: .leading,
            allowsFullSwipe: false
        ) {

            Button {

                togglePinned(
                    map: map
                )

            } label: {

                Label(
                    map.isPinned
                    ? "Unpin"
                    : "Pin",
                    systemImage:
                        map.isPinned
                        ? "pin.slash.fill"
                        : "pin.fill"
                )
            }
            .tint(
                CartographerTheme.primary
            )
        }

        // MARK: Context Menu

        .contextMenu {

            Button {

                togglePinned(
                    map: map
                )

            } label: {

                Label(
                    map.isPinned
                    ? "Unpin Map"
                    : "Pin Map",
                    systemImage:
                        map.isPinned
                        ? "pin.slash.fill"
                        : "pin.fill"
                )
            }

            Button {

                toggleFavorite(
                    map: map
                )

            } label: {

                Label(
                    map.isFavorite
                    ? "Remove Favorite"
                    : "Add Favorite",
                    systemImage:
                        map.isFavorite
                        ? "heart.slash.fill"
                        : "heart.fill"
                )
            }

            Divider()

            Button(
                role: .destructive
            ) {

                mapToDelete = map
                showDeleteAlert = true

            } label: {

                Label(
                    "Delete Map",
                    systemImage: "trash.fill"
                )
            }
        }
    }
}

// MARK: - Thumbnail

private extension AllMapsView {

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

                thumbnailFallback(
                    map: map
                )
            }

        } else if
            !map.thumbnailName.isEmpty,
            UIImage(
                named: map.thumbnailName
            ) != nil
        {

            Image(
                map.thumbnailName
            )
            .resizable()
            .scaledToFill()

        } else {

            thumbnailFallback(
                map: map
            )
        }
    }

    func thumbnailFallback(
        map: MapModel
    ) -> some View {

        ZStack {

            LinearGradient(
                colors: [
                    CartographerTheme.primary
                        .opacity(0.85),
                    Color.blue.opacity(0.75),
                    Color.purple.opacity(0.75)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Image(
                systemName: mapIcon(
                    for: map.name
                )
            )
            .font(
                .system(
                    size: 27,
                    weight: .semibold
                )
            )
            .foregroundStyle(.white)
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

        if name.contains("trip") {

            return "airplane"
        }

        return "map.fill"
    }
}

// MARK: - Empty State

private extension AllMapsView {

    var emptyState: some View {

        VStack(spacing: 14) {

            Image(
                systemName: "map"
            )
            .font(
                .system(
                    size: 38,
                    weight: .medium
                )
            )
            .foregroundStyle(
                CartographerTheme.primary
            )
            .frame(
                width: 72,
                height: 72
            )
            .background {

                CartographerTheme.primary
                    .opacity(0.10)
            }
            .clipShape(Circle())

            Text("No Maps Yet")
                .font(
                    .system(
                        size: 19,
                        weight: .bold,
                        design: .rounded
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )

            Text(
                "Create your first map and start saving the places and routes that matter to you."
            )
            .font(
                .system(size: 12)
            )
            .multilineTextAlignment(.center)
            .foregroundStyle(
                CartographerTheme.textSecondary
            )
            .frame(
                maxWidth: 280
            )

            Button {

                showCreateMap = true

            } label: {

                HStack(spacing: 7) {

                    Image(
                        systemName: "plus"
                    )

                    Text("Create Map")
                }
                .font(
                    .system(
                        size: 13,
                        weight: .semibold
                    )
                )
                .foregroundStyle(.white)
                .padding(
                    .horizontal,
                    18
                )
                .padding(
                    .vertical,
                    11
                )
                .background(
                    CartographerTheme.primaryGradient
                )
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .frame(
            maxWidth: .infinity
        )
        .padding(.vertical, 70)
        .padding(.horizontal, 20)
        .background {

            CartographerTheme.cardBackground
        }
        .clipShape(
            RoundedRectangle(
                cornerRadius: 22,
                style: .continuous
            )
        )
        .overlay {

            RoundedRectangle(
                cornerRadius: 22,
                style: .continuous
            )
            .stroke(
                CartographerTheme.divider,
                lineWidth: 1
            )
        }
    }

    var noSearchResults: some View {

        VStack(spacing: 12) {

            Image(
                systemName: "magnifyingglass"
            )
            .font(
                .system(
                    size: 32,
                    weight: .medium
                )
            )
            .foregroundStyle(
                CartographerTheme.primary
            )

            Text("No Maps Found")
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

            Text(
                "No maps match \"\(searchText)\"."
            )
            .font(
                .system(size: 12)
            )
            .multilineTextAlignment(.center)
            .foregroundStyle(
                CartographerTheme.textSecondary
            )

            Button {

                searchText = ""

            } label: {

                Text("Clear Search")
                    .font(
                        .system(
                            size: 13,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(.white)
                    .padding(
                        .horizontal,
                        16
                    )
                    .padding(
                        .vertical,
                        9
                    )
                    .background(
                        CartographerTheme.primary
                    )
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .frame(
            maxWidth: .infinity
        )
        .padding(.vertical, 55)
        .padding(.horizontal, 20)
        .background {

            CartographerTheme.cardBackground
        }
        .clipShape(
            RoundedRectangle(
                cornerRadius: 20,
                style: .continuous
            )
        )
        .overlay {

            RoundedRectangle(
                cornerRadius: 20,
                style: .continuous
            )
            .stroke(
                CartographerTheme.divider,
                lineWidth: 1
            )
        }
    }
}

// MARK: - Sorting

private extension AllMapsView {

    func sortedMaps(
        _ maps: [MapModel]
    ) -> [MapModel] {

        switch sortOption {

        case .name:

            return maps.sorted {
                $0.name.localizedCaseInsensitiveCompare(
                    $1.name
                ) == .orderedAscending
            }

        case .newest:

            return maps.sorted {
                $0.createdAt > $1.createdAt
            }

        case .oldest:

            return maps.sorted {
                $0.createdAt < $1.createdAt
            }

        case .favorites:

            return maps.sorted {

                if $0.isFavorite != $1.isFavorite {
                    return $0.isFavorite && !$1.isFavorite
                }

                return $0.name.localizedCaseInsensitiveCompare(
                    $1.name
                ) == .orderedAscending
            }

        case .pinned:

            return maps.sorted {

                if $0.isPinned != $1.isPinned {
                    return $0.isPinned && !$1.isPinned
                }

                return $0.name.localizedCaseInsensitiveCompare(
                    $1.name
                ) == .orderedAscending
            }
        }
    }
}

// MARK: - Favorite

private extension AllMapsView {

    func toggleFavorite(
        map: MapModel
    ) {

        map.isFavorite.toggle()

        saveContext(
            message: "Failed to update favorite"
        )
    }
}

// MARK: - Pin

private extension AllMapsView {

    func togglePinned(
        map: MapModel
    ) {

        map.isPinned.toggle()

        saveContext(
            message: "Failed to update pin"
        )
    }
}

// MARK: - Delete

private extension AllMapsView {

    func deleteSelectedMap() {

        guard let map = mapToDelete else {
            return
        }

        let mapID = map.id
        let mapName = map.name

        recentItems.removeMap(
            mapID
        )

        modelContext.delete(
            map
        )

        do {

            try modelContext.save()

            print(
                "🗑️ Deleted map: \(mapName)"
            )

        } catch {

            print(
                "❌ Failed to delete map: \(error)"
            )
        }

        mapToDelete = nil
    }
}

// MARK: - Save

private extension AllMapsView {

    func saveContext(
        message: String
    ) {

        do {

            try modelContext.save()

        } catch {

            print(
                "❌ \(message): \(error)"
            )
        }
    }
}

// MARK: - Floating Add Button

private extension AllMapsView {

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

// MARK: - Preview

#Preview("All Maps") {

    NavigationStack {

        AllMapsView()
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
