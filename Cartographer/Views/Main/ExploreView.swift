//
//  ExploreView.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 05/09/26.
//

import SwiftUI
import SwiftData
import MapKit
import UIKit

struct ExploreView: View {

    // MARK: - SwiftData

    @Query(sort: \MapModel.name)
    private var maps: [MapModel]

    @Query(sort: \PlaceModel.createdAt, order: .reverse)
    private var places: [PlaceModel]

    // MARK: - State

    @State private var selectedCategory = "All"
    @State private var selectedPlace: PlaceModel?
    @State private var selectedMap: MapModel?

    // MARK: - Categories

    private let categories = [
        "All",
        "Food",
        "Coffee",
        "Nature",
        "Temple",
        "Hotel",
        "Shopping",
        "Travel",
        "Work"
    ]

    // MARK: - Computed Properties

    private var filteredPlaces: [PlaceModel] {

        if selectedCategory == "All" {
            return places
        }

        return places.filter {
            $0.category.caseInsensitiveCompare(
                selectedCategory
            ) == .orderedSame
        }
    }

    private var favoriteMaps: [MapModel] {

        maps.filter {
            $0.isFavorite
        }
    }

    private var pinnedMaps: [MapModel] {

        maps.filter {
            $0.isPinned
        }
    }

    // MARK: - Body

    var body: some View {

        ZStack {

            CartographerTheme.background
                .ignoresSafeArea()

            ScrollView(
                showsIndicators: false
            ) {

                VStack(
                    alignment: .leading,
                    spacing: 26
                ) {

                    discoverHeader

                    statisticsSection

                    categoriesSection

                    recentPlacesSection

                    favoriteMapsSection

                    pinnedMapsSection

                    Spacer(minLength: 15)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 30)
            }
        }

        .navigationTitle("Explore")
        .navigationBarTitleDisplayMode(.large)

        // MARK: - Place Navigation

        .navigationDestination(
            item: $selectedPlace
        ) { place in

            PlaceDetailView(
                place: place
            )
        }

        // MARK: - Map Navigation

        .navigationDestination(
            item: $selectedMap
        ) { map in

            MapView(
                map: map,
                focusedRoute: nil
            )
        }
    }
}


// MARK: - Discover Header

private extension ExploreView {

    var discoverHeader: some View {

        ZStack(
            alignment: .bottomLeading
        ) {

            RoundedRectangle(
                cornerRadius: 26,
                style: .continuous
            )
            .fill(
                LinearGradient(
                    colors: [
                        CartographerTheme.primary.opacity(0.18),
                        CartographerTheme.primary.opacity(0.06)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(
                height: 150
            )

            HStack {

                Spacer()

                Image(
                    systemName: "map.fill"
                )
                .font(
                    .system(
                        size: 105,
                        weight: .ultraLight
                    )
                )
                .foregroundStyle(
                    CartographerTheme.primary
                        .opacity(0.12)
                )
                .offset(
                    x: 18,
                    y: -8
                )
            }
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 26,
                    style: .continuous
                )
            )

            VStack(
                alignment: .leading,
                spacing: 8
            ) {

                HStack(spacing: 7) {

                    Image(
                        systemName: "safari.fill"
                    )
                    .font(
                        .system(
                            size: 11,
                            weight: .bold
                        )
                    )

                    Text("DISCOVER")
                        .font(
                            .system(
                                size: 10,
                                weight: .bold
                            )
                        )
                        .tracking(1.2)
                }
                .foregroundStyle(
                    CartographerTheme.primary
                )

                Text(
                    "Your world,\norganized beautifully."
                )
                .font(
                    .system(
                        size: 22,
                        weight: .bold,
                        design: .rounded
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )
                .lineSpacing(1)

                Text(
                    "Explore your saved places and favorite maps."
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
            }
            .padding(20)
        }
    }
}


// MARK: - Statistics

private extension ExploreView {

    var statisticsSection: some View {

        HStack(spacing: 10) {

            statisticCard(
                icon: "map.fill",
                value: maps.count,
                title: "Maps"
            )

            statisticCard(
                icon: "mappin.and.ellipse",
                value: places.count,
                title: "Places"
            )

            statisticCard(
                icon: "heart.fill",
                value: favoriteMaps.count,
                title: "Favorites"
            )
        }
    }

    func statisticCard(
        icon: String,
        value: Int,
        title: String
    ) -> some View {

        VStack(
            alignment: .leading,
            spacing: 8
        ) {

            ZStack {

                RoundedRectangle(
                    cornerRadius: 10,
                    style: .continuous
                )
                .fill(
                    CartographerTheme.primary
                        .opacity(0.10)
                )
                .frame(
                    width: 32,
                    height: 32
                )

                Image(
                    systemName: icon
                )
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

            Text("\(value)")
                .font(
                    .system(
                        size: 20,
                        weight: .bold,
                        design: .rounded
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )

            Text(title)
                .font(
                    .system(
                        size: 10,
                        weight: .medium
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        .padding(13)
        .background(
            .ultraThinMaterial
        )
        .clipShape(
            RoundedRectangle(
                cornerRadius: 18,
                style: .continuous
            )
        )
    }
}


// MARK: - Categories

private extension ExploreView {

    var categoriesSection: some View {

        VStack(
            alignment: .leading,
            spacing: 13
        ) {

            sectionHeader(
                title: "Browse Categories",
                icon: "square.grid.2x2.fill"
            )

            ScrollView(
                .horizontal,
                showsIndicators: false
            ) {

                HStack(spacing: 8) {

                    ForEach(
                        categories,
                        id: \.self
                    ) { category in

                        categoryPill(
                            category
                        )
                    }
                }
            }
        }
    }

    func categoryPill(
        _ category: String
    ) -> some View {

        let selected =
            selectedCategory == category

        return Button {

            withAnimation(
                .easeInOut(duration: 0.2)
            ) {

                selectedCategory =
                    category
            }

        } label: {

            HStack(spacing: 7) {

                Image(
                    systemName:
                        categoryIcon(
                            for: category
                        )
                )
                .font(
                    .system(
                        size: 11,
                        weight: .semibold
                    )
                )

                Text(category)
                    .font(
                        .system(
                            size: 12,
                            weight: .semibold
                        )
                    )
            }
            .foregroundStyle(
                selected
                ? .white
                : CartographerTheme.textPrimary
            )
            .padding(
                .horizontal,
                14
            )
            .frame(height: 38)
            .background {

                if selected {

                    Capsule()
                        .fill(
                            CartographerTheme.primary
                        )

                } else {

                    Capsule()
                        .fill(
                            .ultraThinMaterial
                        )
                        .overlay {

                            Capsule()
                                .stroke(
                                    CartographerTheme.textSecondary
                                        .opacity(0.10),
                                    lineWidth: 0.7
                                )
                        }
                }
            }
        }
        .buttonStyle(.plain)
    }
}


// MARK: - Recent Places

private extension ExploreView {

    @ViewBuilder
    var recentPlacesSection: some View {

        if !filteredPlaces.isEmpty {

            VStack(
                alignment: .leading,
                spacing: 13
            ) {

                HStack {

                    sectionHeader(
                        title:
                            selectedCategory == "All"
                            ? "Recent Places"
                            : selectedCategory,
                        icon:
                            "mappin.circle.fill"
                    )

                    Spacer()

                    Text(
                        "\(filteredPlaces.count)"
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

                LazyVStack(
                    spacing: 9
                ) {

                    ForEach(
                        Array(
                            filteredPlaces.prefix(6)
                        )
                    ) { place in

                        placeRow(
                            place
                        )
                    }
                }
            }

        } else if !places.isEmpty {

            noCategoryResults

        } else {

            emptyPlacesState
        }
    }


    func placeRow(
        _ place: PlaceModel
    ) -> some View {

        Button {

            selectedPlace = place

        } label: {

            HStack(spacing: 13) {

                ZStack {

                    RoundedRectangle(
                        cornerRadius: 14,
                        style: .continuous
                    )
                    .fill(
                        CartographerTheme.primary
                            .opacity(0.10)
                    )
                    .frame(
                        width: 52,
                        height: 52
                    )

                    Image(
                        systemName:
                            categoryIcon(
                                for:
                                    place.category
                            )
                    )
                    .font(
                        .system(
                            size: 18,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.primary
                    )
                }

                VStack(
                    alignment: .leading,
                    spacing: 5
                ) {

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

                    HStack(spacing: 5) {

                        Text(place.category)

                        if let map = place.map {

                            Text("•")

                            Text(map.name)
                                .lineLimit(1)
                        }
                    }
                    .font(
                        .system(
                            size: 10,
                            weight: .medium
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                    )
                }

                Spacer()

                ZStack {

                    Circle()
                        .fill(
                            CartographerTheme.primary
                                .opacity(0.08)
                        )
                        .frame(
                            width: 30,
                            height: 30
                        )

                    Image(
                        systemName:
                            "chevron.right"
                    )
                    .font(
                        .system(
                            size: 9,
                            weight: .bold
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.primary
                    )
                }
            }
            .padding(10)
            .background(
                .ultraThinMaterial
            )
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 18,
                    style: .continuous
                )
            )
        }
        .buttonStyle(.plain)
    }


    var noCategoryResults: some View {

        VStack(spacing: 8) {

            Image(
                systemName:
                    categoryIcon(
                        for: selectedCategory
                    )
            )
            .font(
                .system(
                    size: 22,
                    weight: .medium
                )
            )
            .foregroundStyle(
                CartographerTheme.primary
            )

            Text(
                "No \(selectedCategory) places yet"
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
                "Save a place in this category to see it here."
            )
            .font(
                .system(
                    size: 11
                )
            )
            .foregroundStyle(
                CartographerTheme.textSecondary
            )
        }
        .frame(
            maxWidth: .infinity
        )
        .padding(.vertical, 25)
    }


    var emptyPlacesState: some View {

        VStack(
            spacing: 10
        ) {

            ZStack {

                Circle()
                    .fill(
                        CartographerTheme.primary
                            .opacity(0.10)
                    )
                    .frame(
                        width: 65,
                        height: 65
                    )

                Image(
                    systemName:
                        "mappin.and.ellipse"
                )
                .font(
                    .system(
                        size: 25,
                        weight: .medium
                    )
                )
                .foregroundStyle(
                    CartographerTheme.primary
                )
            }

            Text("No Places Saved")
                .font(
                    .system(
                        size: 15,
                        weight: .bold,
                        design: .rounded
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )

            Text(
                "Add places to your maps and they'll appear here."
            )
            .font(
                .system(
                    size: 11
                )
            )
            .foregroundStyle(
                CartographerTheme.textSecondary
            )
            .multilineTextAlignment(.center)
        }
        .frame(
            maxWidth: .infinity
        )
        .padding(.vertical, 25)
    }
}


// MARK: - Favorite Maps

private extension ExploreView {

    @ViewBuilder
    var favoriteMapsSection: some View {

        if !favoriteMaps.isEmpty {

            VStack(
                alignment: .leading,
                spacing: 13
            ) {

                sectionHeader(
                    title: "Favorite Maps",
                    icon: "heart.fill"
                )

                ScrollView(
                    .horizontal,
                    showsIndicators: false
                ) {

                    HStack(spacing: 13) {

                        ForEach(
                            favoriteMaps
                        ) { map in

                            favoriteMapCard(
                                map
                            )
                        }
                    }
                }
            }
        }
    }


    func favoriteMapCard(
        _ map: MapModel
    ) -> some View {

        Button {

            selectedMap = map

        } label: {

            ZStack(
                alignment: .bottomLeading
            ) {

                mapThumbnail(
                    map
                )
                .frame(
                    width: 205,
                    height: 145
                )

                LinearGradient(
                    colors: [
                        .clear,
                        .black.opacity(0.78)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )

                VStack(
                    alignment: .leading,
                    spacing: 5
                ) {

                    HStack(spacing: 5) {

                        Image(
                            systemName:
                                "heart.fill"
                        )
                        .font(
                            .system(
                                size: 8,
                                weight: .bold
                            )
                        )

                        Text("FAVORITE")
                            .font(
                                .system(
                                    size: 8,
                                    weight: .bold
                                )
                            )
                            .tracking(0.8)
                    }
                    .foregroundStyle(
                        .white.opacity(0.9)
                    )

                    Text(map.name)
                        .font(
                            .system(
                                size: 15,
                                weight: .bold,
                                design: .rounded
                            )
                        )
                        .foregroundStyle(.white)
                        .lineLimit(1)

                    Text(
                        "\(map.placeCount) places  •  \(map.routeCount) routes"
                    )
                    .font(
                        .system(
                            size: 9,
                            weight: .medium
                        )
                    )
                    .foregroundStyle(
                        .white.opacity(0.78)
                    )
                }
                .padding(14)
            }
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 21,
                    style: .continuous
                )
            )
            .shadow(
                color:
                    .black.opacity(0.10),
                radius: 10,
                y: 5
            )
        }
        .buttonStyle(.plain)
    }
}


// MARK: - Pinned Maps

private extension ExploreView {

    @ViewBuilder
    var pinnedMapsSection: some View {

        if !pinnedMaps.isEmpty {

            VStack(
                alignment: .leading,
                spacing: 13
            ) {

                sectionHeader(
                    title: "Pinned Maps",
                    icon: "pin.fill"
                )

                LazyVStack(
                    spacing: 9
                ) {

                    ForEach(
                        pinnedMaps
                    ) { map in

                        pinnedMapRow(
                            map
                        )
                    }
                }
            }
        }
    }


    func pinnedMapRow(
        _ map: MapModel
    ) -> some View {

        Button {

            selectedMap = map

        } label: {

            HStack(spacing: 12) {

                mapThumbnail(
                    map
                )
                .frame(
                    width: 58,
                    height: 58
                )
                .clipShape(
                    RoundedRectangle(
                        cornerRadius: 15,
                        style: .continuous
                    )
                )

                VStack(
                    alignment: .leading,
                    spacing: 5
                ) {

                    HStack(spacing: 6) {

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

                        Image(
                            systemName:
                                "pin.fill"
                        )
                        .font(
                            .system(
                                size: 8,
                                weight: .bold
                            )
                        )
                        .foregroundStyle(
                            CartographerTheme.primary
                        )
                    }

                    Text(
                        "\(map.placeCount) places  •  \(map.routeCount) routes"
                    )
                    .font(
                        .system(
                            size: 10,
                            weight: .medium
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                    )
                }

                Spacer()

                Image(
                    systemName:
                        "chevron.right"
                )
                .font(
                    .system(
                        size: 10,
                        weight: .bold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
            }
            .padding(9)
            .background(
                .ultraThinMaterial
            )
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 18,
                    style: .continuous
                )
            )
        }
        .buttonStyle(.plain)
    }
}


// MARK: - Map Thumbnail

private extension ExploreView {

    @ViewBuilder
    func mapThumbnail(
        _ map: MapModel
    ) -> some View {

        // MARK: Local Image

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

        }

        // MARK: Built-in Asset Image

        else if !map.thumbnailName.isEmpty,
                UIImage(
                    named: map.thumbnailName
                ) != nil {

            Image(
                map.thumbnailName
            )
            .resizable()
            .scaledToFill()

        }

        // MARK: Fallback

        else {

            thumbnailFallback
        }
    }

    var thumbnailFallback: some View {

        ZStack {

            LinearGradient(
                colors: [
                    CartographerTheme.primary
                        .opacity(0.20),
                    CartographerTheme.primary
                        .opacity(0.06)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Image(
                systemName:
                    "map.fill"
            )
            .font(
                .system(
                    size: 27,
                    weight: .medium
                )
            )
            .foregroundStyle(
                CartographerTheme.primary
                    .opacity(0.65)
            )
        }
    }
}


// MARK: - Section Header

private extension ExploreView {

    func sectionHeader(
        title: String,
        icon: String
    ) -> some View {

        HStack(spacing: 7) {

            Image(
                systemName: icon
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

            Text(title)
                .font(
                    .system(
                        size: 15,
                        weight: .bold,
                        design: .rounded
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )
        }
    }
}


// MARK: - Category Icons

private extension ExploreView {

    func categoryIcon(
        for category: String
    ) -> String {

        switch category.lowercased() {

        case "all":
            return "square.grid.2x2.fill"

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
            return "mappin"
        }
    }
}


// MARK: - Preview

#Preview("Explore") {

    ExplorePreview()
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


private struct ExplorePreview: View {

    @Environment(\.modelContext)
    private var modelContext

    @State private var inserted = false

    var body: some View {

        NavigationStack {

            ExploreView()
        }
        .task {

            guard !inserted else {
                return
            }

            inserted = true

            let kedarnath =
                MapModel(
                    name: "Kedarnath Trip",
                    placeCount: 2,
                    routeCount: 1,
                    thumbnailName: "KedarnathTrip",
                    isPinned: true,
                    isFavorite: true
                )

            let coffee =
                MapModel(
                    name: "Coffee Shops I Love",
                    placeCount: 1,
                    routeCount: 0,
                    thumbnailName: "CoffeeShops",
                    isPinned: false,
                    isFavorite: true
                )

            let weekend =
                MapModel(
                    name: "Weekend Hikes",
                    placeCount: 1,
                    routeCount: 0,
                    thumbnailName: "WeekendHikes",
                    isPinned: false,
                    isFavorite: false
                )

            let temple =
                PlaceModel(
                    name: "Kedarnath Temple",
                    category: "Temple",
                    notes:
                        "Beautiful Himalayan temple.",
                    latitude: 30.7352,
                    longitude: 79.0669,
                    map: kedarnath
                )

            let nature =
                PlaceModel(
                    name: "Gaurikund",
                    category: "Nature",
                    notes:
                        "Starting point for the Kedarnath trek.",
                    latitude: 30.6348,
                    longitude: 79.0183,
                    map: kedarnath
                )

            let cafe =
                PlaceModel(
                    name: "Mountain Coffee",
                    category: "Coffee",
                    notes:
                        "A peaceful place to enjoy coffee.",
                    latitude: 23.0225,
                    longitude: 72.5714,
                    map: coffee
                )

            let hike =
                PlaceModel(
                    name: "Himalayan Trail",
                    category: "Nature",
                    notes:
                        "Beautiful mountain hiking route.",
                    latitude: 30.7500,
                    longitude: 79.0800,
                    map: weekend
                )

            modelContext.insert(kedarnath)
            modelContext.insert(coffee)
            modelContext.insert(weekend)

            modelContext.insert(temple)
            modelContext.insert(nature)
            modelContext.insert(cafe)
            modelContext.insert(hike)

            do {

                try modelContext.save()

            } catch {

                print(
                    "❌ Explore preview save failed: \(error)"
                )
            }
        }
    }
}
