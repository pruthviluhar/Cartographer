//
//  SearchView.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 05/09/26.
//

import SwiftUI
import SwiftData
import MapKit
import UIKit

struct SearchView: View {

    // MARK: - SwiftData

    @Query(sort: \MapModel.name)
    private var maps: [MapModel]

    @Query(sort: \PlaceModel.name)
    private var places: [PlaceModel]

    // MARK: - Recent Items

    @ObservedObject
    private var recentItems =
        RecentItemsManager.shared

    // MARK: - State

    @State private var searchText = ""
    @State private var selectedFilter: SearchFilter = .all

    @State private var selectedMap: MapModel?
    @State private var selectedPlace: PlaceModel?

    @FocusState private var searchFocused: Bool

    // MARK: - Filter

    enum SearchFilter: String, CaseIterable, Identifiable {

        case all = "All"
        case maps = "Maps"
        case places = "Places"

        var id: String {
            rawValue
        }

        var icon: String {

            switch self {

            case .all:
                return "square.grid.2x2.fill"

            case .maps:
                return "map.fill"

            case .places:
                return "mappin.circle.fill"
            }
        }
    }

    // MARK: - Search

    private var query: String {

        searchText
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            )
            .lowercased()
    }

    private var filteredMaps: [MapModel] {

        guard !query.isEmpty else {
            return maps
        }

        return maps.filter {

            $0.name
                .lowercased()
                .contains(query)
        }
    }

    private var filteredPlaces: [PlaceModel] {

        guard !query.isEmpty else {
            return places
        }

        return places.filter {

            $0.name
                .lowercased()
                .contains(query) ||

            $0.category
                .lowercased()
                .contains(query) ||

            $0.notes
                .lowercased()
                .contains(query)
        }
    }

    // MARK: - Has Results

    private var hasResults: Bool {

        switch selectedFilter {

        case .all:

            return !filteredMaps.isEmpty ||
                   !filteredPlaces.isEmpty

        case .maps:

            return !filteredMaps.isEmpty

        case .places:

            return !filteredPlaces.isEmpty
        }
    }

    // MARK: - Recent Maps

    private var recentMaps: [MapModel] {

        recentItems.items.compactMap { item in

            guard item.type == .map else {
                return nil
            }

            return maps.first {
                $0.id == item.id
            }
        }
    }

    // MARK: - Recent Places

    private var recentPlaces: [PlaceModel] {

        recentItems.items.compactMap { item in

            guard item.type == .place else {
                return nil
            }

            return places.first {
                $0.id == item.id
            }
        }
    }

    // MARK: - Body

    var body: some View {

        ZStack {

            background

            ScrollView(
                showsIndicators: false
            ) {

                VStack(
                    alignment: .leading,
                    spacing: 22
                ) {

                    heroHeader

                    searchField

                    filterBar

                    if query.isEmpty {

                        discoverSection

                    } else if !hasResults {

                        emptyState

                    } else {

                        searchResults
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, 40)
            }
        }
        .navigationTitle("Search")
        .navigationBarTitleDisplayMode(.large)

        .navigationDestination(
            item: $selectedMap
        ) { map in

            MapView(
                map: map,
                focusedRoute: nil
            )
            .onAppear {

                recentItems.recordMap(map)
            }
        }

        .navigationDestination(
            item: $selectedPlace
        ) { place in

            PlaceDetailView(
                place: place
            )
            .onAppear {

                recentItems.recordPlace(place)
            }
        }
    }
}

// MARK: - Background

private extension SearchView {

    var background: some View {

        ZStack {

            CartographerTheme.background
                .ignoresSafeArea()

            Circle()
                .fill(
                    CartographerTheme.primary
                        .opacity(0.055)
                )
                .frame(
                    width: 260,
                    height: 260
                )
                .blur(radius: 45)
                .offset(
                    x: 150,
                    y: -300
                )

            Circle()
                .fill(
                    CartographerTheme.primary
                        .opacity(0.035)
                )
                .frame(
                    width: 220,
                    height: 220
                )
                .blur(radius: 50)
                .offset(
                    x: -160,
                    y: 280
                )
        }
    }
}

// MARK: - Hero

private extension SearchView {

    var heroHeader: some View {

        HStack(
            alignment: .center,
            spacing: 14
        ) {

            VStack(
                alignment: .leading,
                spacing: 4
            ) {

                Text("Where to next?")
                    .font(
                        .system(
                            size: 25,
                            weight: .bold,
                            design: .rounded
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textPrimary
                    )

                HStack(spacing: 7) {

                    Text("")
                        .font(
                            .system(
                                size: 34,
                                weight: .bold,
                                design: .rounded
                            )
                        )
                        .foregroundStyle(
                            CartographerTheme.textPrimary
                        )

                    Image(
                        systemName: "sparkles"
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

                Text(
                    "Find your maps, places and discoveries."
                )
                .font(
                    .system(
                        size: 12,
                        weight: .regular
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
                .padding(.top, 4)
            }

            Spacer()

            ZStack {

                Circle()
                    .fill(.ultraThinMaterial)

                Circle()
                    .fill(
                        CartographerTheme.primary
                            .opacity(0.08)
                    )

                Circle()
                    .stroke(
                        CartographerTheme.textSecondary
                            .opacity(0.10),
                        lineWidth: 1
                    )

                Image(
                    systemName: "magnifyingglass"
                )
                .font(
                    .system(
                        size: 21,
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.primary
                )
            }
            .frame(
                width: 58,
                height: 58
            )
            .shadow(
                color: .black.opacity(0.08),
                radius: 12,
                y: 5
            )
        }
    }
}

// MARK: - Search Field

private extension SearchView {

    var searchField: some View {

        HStack(spacing: 12) {

            ZStack {

                Circle()
                    .fill(
                        CartographerTheme.primary
                            .opacity(0.10)
                    )
                    .frame(
                        width: 34,
                        height: 34
                    )

                Image(
                    systemName: "magnifyingglass"
                )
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

            TextField(
                "Search maps, places...",
                text: $searchText
            )
            .font(
                .system(
                    size: 15,
                    weight: .medium
                )
            )
            .foregroundStyle(
                CartographerTheme.textPrimary
            )
            .focused($searchFocused)
            .submitLabel(.search)

            if !searchText.isEmpty {

                Button {

                    withAnimation(
                        .easeInOut(duration: 0.2)
                    ) {

                        searchText = ""
                    }

                } label: {

                    Image(
                        systemName:
                            "xmark.circle.fill"
                    )
                    .font(
                        .system(
                            size: 18,
                            weight: .medium
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                            .opacity(0.75)
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 13)
        .frame(height: 58)
        .background {

            RoundedRectangle(
                cornerRadius: 20,
                style: .continuous
            )
            .fill(.ultraThinMaterial)
        }
        .overlay {

            RoundedRectangle(
                cornerRadius: 20,
                style: .continuous
            )
            .stroke(
                searchFocused
                ? CartographerTheme.primary
                    .opacity(0.40)
                : CartographerTheme.textSecondary
                    .opacity(0.10),
                lineWidth: 1
            )
        }
        .shadow(
            color: .black.opacity(
                searchFocused ? 0.11 : 0.06
            ),
            radius: searchFocused ? 18 : 12,
            y: 6
        )
        .animation(
            .easeInOut(duration: 0.22),
            value: searchFocused
        )
    }
}

// MARK: - Filter Bar

private extension SearchView {

    var filterBar: some View {

        HStack(spacing: 5) {

            ForEach(
                SearchFilter.allCases
            ) { filter in

                filterButton(filter)
            }
        }
        .padding(5)
        .background {

            Capsule()
                .fill(.ultraThinMaterial)
        }
        .overlay {

            Capsule()
                .stroke(
                    CartographerTheme.textSecondary
                        .opacity(0.09),
                    lineWidth: 1
                )
        }
        .shadow(
            color: .black.opacity(0.045),
            radius: 10,
            y: 4
        )
    }

    func filterButton(
        _ filter: SearchFilter
    ) -> some View {

        let selected =
            selectedFilter == filter

        return Button {

            withAnimation(
                .spring(
                    response: 0.32,
                    dampingFraction: 0.78
                )
            ) {

                selectedFilter = filter
            }

        } label: {

            HStack(spacing: 7) {

                Image(
                    systemName: filter.icon
                )
                .font(
                    .system(
                        size: 11,
                        weight: .bold
                    )
                )

                Text(filter.rawValue)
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
                : CartographerTheme.textSecondary
            )
            .frame(
                maxWidth: .infinity
            )
            .frame(height: 36)
            .background {

                if selected {

                    Capsule()
                        .fill(
                            CartographerTheme.primary
                        )
                        .overlay {

                            Capsule()
                                .stroke(
                                    .white.opacity(0.18),
                                    lineWidth: 1
                                )
                        }
                        .shadow(
                            color:
                                CartographerTheme.primary
                                    .opacity(0.25),
                            radius: 8,
                            y: 3
                        )
                }
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Discover

private extension SearchView {

    var discoverSection: some View {

        VStack(
            alignment: .leading,
            spacing: 22
        ) {

            sectionHeader(
                title: "Your collection",
                subtitle: "Everything you've saved",
                icon: "square.stack.3d.up.fill"
            )

            statisticsCards

            recentlyViewedSection

            if !maps.isEmpty {

                yourMapsSection
            }

            if !places.isEmpty {

                savedPlacesPreview
            }
        }
    }
}

// MARK: - Statistics

private extension SearchView {

    var statisticsCards: some View {

        HStack(spacing: 10) {

            statisticCard(
                value: maps.count,
                title: "Maps",
                icon: "map.fill"
            )

            statisticCard(
                value: places.count,
                title: "Places",
                icon: "mappin.circle.fill"
            )

            statisticCard(
                value: maps.filter {
                    $0.isFavorite
                }.count,
                title: "Favorites",
                icon: "heart.fill"
            )
        }
    }

    func statisticCard(
        value: Int,
        title: String,
        icon: String
    ) -> some View {

        VStack(
            alignment: .leading,
            spacing: 9
        ) {

            ZStack {

                RoundedRectangle(
                    cornerRadius: 10,
                    style: .continuous
                )
                .fill(
                    CartographerTheme.primary
                        .opacity(0.09)
                )
                .frame(
                    width: 31,
                    height: 31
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
                        size: 24,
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
        .padding(14)
        .background {

            RoundedRectangle(
                cornerRadius: 18,
                style: .continuous
            )
            .fill(.ultraThinMaterial)
        }
        .overlay {

            RoundedRectangle(
                cornerRadius: 18,
                style: .continuous
            )
            .stroke(
                CartographerTheme.textSecondary
                    .opacity(0.08),
                lineWidth: 1
            )
        }
        .shadow(
            color: .black.opacity(0.04),
            radius: 10,
            y: 4
        )
    }
}

// MARK: - Recently Viewed

private extension SearchView {

    var recentlyViewedSection: some View {

        VStack(
            alignment: .leading,
            spacing: 13
        ) {

            HStack {

                sectionHeader(
                    title: "Recently Viewed",
                    subtitle: "Your latest activity",
                    icon: "clock.arrow.circlepath"
                )

                Spacer()

                if !recentItems.items.isEmpty {

                    Button {

                        withAnimation(
                            .easeInOut(duration: 0.2)
                        ) {

                            recentItems.clearAll()
                        }

                    } label: {

                        Text("Clear")
                            .font(
                                .system(
                                    size: 11,
                                    weight: .semibold
                                )
                            )
                            .foregroundStyle(
                                CartographerTheme.primary
                            )
                    }
                    .buttonStyle(.plain)
                }
            }

            if recentItems.items.isEmpty {

                recentEmptyView

            } else {

                ForEach(
                    recentItems.items
                ) { item in

                    recentRow(
                        item: item
                    )
                }
            }
        }
    }

    @ViewBuilder
    func recentRow(
        item: RecentItemsManager.RecentItem
    ) -> some View {

        switch item.type {

        case .map:

            if let map =
                maps.first(where: {
                    $0.id == item.id
                }) {

                recentMapRow(
                    map: map
                )
            }

        case .place:

            if let place =
                places.first(where: {
                    $0.id == item.id
                }) {

                recentPlaceRow(
                    place: place
                )
            }
        }
    }

    func recentMapRow(
        map: MapModel
    ) -> some View {

        Button {

            recentItems.recordMap(map)

            selectedMap = map

        } label: {

            HStack(spacing: 12) {

                mapThumbnail(
                    map
                )
                .frame(
                    width: 54,
                    height: 54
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

                        Image(
                            systemName: "map.fill"
                        )
                        .font(
                            .system(
                                size: 10,
                                weight: .bold
                            )
                        )
                        .foregroundStyle(
                            CartographerTheme.primary
                        )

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
                    }

                    HStack(spacing: 7) {

                        Text(
                            "\(map.places.count) Places"
                        )

                        Text("•")

                        Text(
                            "\(map.routes.count) Routes"
                        )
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

                recentArrow
            }
            .padding(10)
            .background {

                RoundedRectangle(
                    cornerRadius: 19,
                    style: .continuous
                )
                .fill(.ultraThinMaterial)
            }
            .overlay {

                RoundedRectangle(
                    cornerRadius: 19,
                    style: .continuous
                )
                .stroke(
                    CartographerTheme.textSecondary
                        .opacity(0.08),
                    lineWidth: 1
                )
            }
        }
        .buttonStyle(.plain)
    }

    func recentPlaceRow(
        place: PlaceModel
    ) -> some View {

        Button {

            recentItems.recordPlace(place)

            selectedPlace = place

        } label: {

            HStack(spacing: 12) {

                ZStack {

                    RoundedRectangle(
                        cornerRadius: 15,
                        style: .continuous
                    )
                    .fill(
                        CartographerTheme.primary
                            .opacity(0.09)
                    )

                    Image(
                        systemName:
                            categoryIcon(
                                for: place.category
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
                .frame(
                    width: 54,
                    height: 54
                )

                VStack(
                    alignment: .leading,
                    spacing: 5
                ) {

                    HStack(spacing: 6) {

                        Image(
                            systemName:
                                "mappin.circle.fill"
                        )
                        .font(
                            .system(
                                size: 10,
                                weight: .bold
                            )
                        )
                        .foregroundStyle(
                            CartographerTheme.primary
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
                    }

                    HStack(spacing: 6) {

                        Text(place.category)

                        if let map = place.map {

                            Circle()
                                .frame(
                                    width: 3,
                                    height: 3
                                )
                                .foregroundStyle(
                                    CartographerTheme
                                        .textSecondary
                                )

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

                recentArrow
            }
            .padding(10)
            .background {

                RoundedRectangle(
                    cornerRadius: 19,
                    style: .continuous
                )
                .fill(.ultraThinMaterial)
            }
            .overlay {

                RoundedRectangle(
                    cornerRadius: 19,
                    style: .continuous
                )
                .stroke(
                    CartographerTheme.textSecondary
                        .opacity(0.08),
                    lineWidth: 1
                )
            }
        }
        .buttonStyle(.plain)
    }

    var recentArrow: some View {

        ZStack {

            Circle()
                .fill(
                    CartographerTheme.textSecondary
                        .opacity(0.065)
                )

            Image(
                systemName: "arrow.up.right"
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
        .frame(
            width: 30,
            height: 30
        )
    }

    var recentEmptyView: some View {

        HStack(spacing: 12) {

            ZStack {

                Circle()
                    .fill(
                        CartographerTheme.primary
                            .opacity(0.08)
                    )

                Image(
                    systemName:
                        "clock.arrow.circlepath"
                )
                .font(
                    .system(
                        size: 17,
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.primary
                )
            }
            .frame(
                width: 44,
                height: 44
            )

            VStack(
                alignment: .leading,
                spacing: 3
            ) {

                Text("Nothing here yet")
                    .font(
                        .system(
                            size: 13,
                            weight: .semibold,
                            design: .rounded
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textPrimary
                    )

                Text(
                    "Maps and places you open will appear here."
                )
                .font(
                    .system(size: 11)
                )
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
            }

            Spacer()
        }
        .padding(14)
        .background {

            RoundedRectangle(
                cornerRadius: 18,
                style: .continuous
            )
            .fill(.ultraThinMaterial)
        }
        .overlay {

            RoundedRectangle(
                cornerRadius: 18,
                style: .continuous
            )
            .stroke(
                CartographerTheme.textSecondary
                    .opacity(0.08),
                lineWidth: 1
            )
        }
    }
}

// MARK: - Your Maps

private extension SearchView {

    var yourMapsSection: some View {

        VStack(
            alignment: .leading,
            spacing: 13
        ) {

            sectionHeader(
                title: "Your Maps",
                subtitle: "Recently added collections",
                icon: "map.fill"
            )

            ForEach(
                Array(
                    maps.prefix(4)
                )
            ) { map in

                mapRow(map)
            }
        }
    }
}

// MARK: - Saved Places

private extension SearchView {

    var savedPlacesPreview: some View {

        VStack(
            alignment: .leading,
            spacing: 13
        ) {

            sectionHeader(
                title: "Saved Places",
                subtitle: "Your latest discoveries",
                icon: "mappin.circle.fill"
            )

            ForEach(
                Array(
                    places.prefix(3)
                )
            ) { place in

                placeRow(place)
            }
        }
    }
}

// MARK: - Search Results

private extension SearchView {

    var searchResults: some View {

        VStack(
            alignment: .leading,
            spacing: 24
        ) {

            if (
                selectedFilter == .all ||
                selectedFilter == .maps
            ) &&
            !filteredMaps.isEmpty {

                VStack(
                    alignment: .leading,
                    spacing: 13
                ) {

                    sectionHeader(
                        title: "Maps",
                        subtitle:
                            "\(filteredMaps.count) result\(filteredMaps.count == 1 ? "" : "s")",
                        icon: "map.fill"
                    )

                    ForEach(
                        filteredMaps
                    ) { map in

                        mapRow(map)
                    }
                }
            }

            if (
                selectedFilter == .all ||
                selectedFilter == .places
            ) &&
            !filteredPlaces.isEmpty {

                VStack(
                    alignment: .leading,
                    spacing: 13
                ) {

                    sectionHeader(
                        title: "Places",
                        subtitle:
                            "\(filteredPlaces.count) result\(filteredPlaces.count == 1 ? "" : "s")",
                        icon: "mappin.circle.fill"
                    )

                    ForEach(
                        filteredPlaces
                    ) { place in

                        placeRow(place)
                    }
                }
            }
        }
    }
}

// MARK: - Section Header

private extension SearchView {

    func sectionHeader(
        title: String,
        subtitle: String,
        icon: String
    ) -> some View {

        HStack {

            HStack(spacing: 9) {

                ZStack {

                    RoundedRectangle(
                        cornerRadius: 10,
                        style: .continuous
                    )
                    .fill(
                        CartographerTheme.primary
                            .opacity(0.09)
                    )
                    .frame(
                        width: 31,
                        height: 31
                    )

                    Image(
                        systemName: icon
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

                VStack(
                    alignment: .leading,
                    spacing: 2
                ) {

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

                    Text(subtitle)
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
            }

            Spacer()
        }
    }
}

// MARK: - Map Row

private extension SearchView {

    func mapRow(
        _ map: MapModel
    ) -> some View {

        Button {

            recentItems.recordMap(map)

            selectedMap = map

        } label: {

            HStack(spacing: 13) {

                mapThumbnail(map)

                VStack(
                    alignment: .leading,
                    spacing: 7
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

                        if map.isPinned {

                            Image(
                                systemName: "pin.fill"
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

                        if map.isFavorite {

                            Image(
                                systemName: "heart.fill"
                            )
                            .font(
                                .system(
                                    size: 9,
                                    weight: .bold
                                )
                            )
                            .foregroundStyle(.pink)
                        }
                    }

                    HStack(spacing: 12) {

                        metadataItem(
                            icon: "mappin.circle.fill",
                            value:
                                "\(map.placeCount)"
                        )

                        metadataItem(
                            icon:
                                "point.topleft.down.to.point.bottomright.curvepath",
                            value:
                                "\(map.routeCount)"
                        )
                    }
                }

                Spacer()

                rowArrow
            }
            .padding(11)
            .background {

                RoundedRectangle(
                    cornerRadius: 20,
                    style: .continuous
                )
                .fill(.ultraThinMaterial)
            }
            .overlay {

                RoundedRectangle(
                    cornerRadius: 20,
                    style: .continuous
                )
                .stroke(
                    CartographerTheme.textSecondary
                        .opacity(0.08),
                    lineWidth: 1
                )
            }
            .shadow(
                color: .black.opacity(0.045),
                radius: 12,
                y: 5
            )
        }
        .buttonStyle(.plain)
    }

    func metadataItem(
        icon: String,
        value: String
    ) -> some View {

        HStack(spacing: 4) {

            Image(systemName: icon)

            Text(value)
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

    var rowArrow: some View {

        ZStack {

            Circle()
                .fill(
                    CartographerTheme.textSecondary
                        .opacity(0.065)
                )

            Image(
                systemName: "arrow.up.right"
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
        .frame(
            width: 30,
            height: 30
        )
    }
}

// MARK: - Map Thumbnail

private extension SearchView {

    @ViewBuilder
    func mapThumbnail(
        _ map: MapModel
    ) -> some View {

        ZStack(alignment: .bottomTrailing) {

            if map.thumbnailName.hasPrefix(
                "local:"
            ) {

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

            LinearGradient(
                colors: [
                    .clear,
                    .black.opacity(0.20)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .frame(
            width: 64,
            height: 64
        )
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
                .white.opacity(0.12),
                lineWidth: 1
            )
        }
    }

    var thumbnailFallback: some View {

        ZStack {

            LinearGradient(
                colors: [
                    CartographerTheme.primary
                        .opacity(0.18),
                    CartographerTheme.primary
                        .opacity(0.05)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Image(
                systemName: "map.fill"
            )
            .font(
                .system(
                    size: 21,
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

// MARK: - Place Row

private extension SearchView {

    func placeRow(
        _ place: PlaceModel
    ) -> some View {

        Button {

            recentItems.recordPlace(place)

            selectedPlace = place

        } label: {

            HStack(spacing: 13) {

                ZStack {

                    RoundedRectangle(
                        cornerRadius: 16,
                        style: .continuous
                    )
                    .fill(.ultraThinMaterial)

                    RoundedRectangle(
                        cornerRadius: 16,
                        style: .continuous
                    )
                    .fill(
                        CartographerTheme.primary
                            .opacity(0.08)
                    )

                    Image(
                        systemName:
                            categoryIcon(
                                for: place.category
                            )
                    )
                    .font(
                        .system(
                            size: 19,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.primary
                    )
                }
                .frame(
                    width: 56,
                    height: 56
                )
                .overlay {

                    RoundedRectangle(
                        cornerRadius: 16,
                        style: .continuous
                    )
                    .stroke(
                        CartographerTheme.primary
                            .opacity(0.10),
                        lineWidth: 1
                    )
                }

                VStack(
                    alignment: .leading,
                    spacing: 6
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

                    HStack(spacing: 6) {

                        Text(place.category)

                        if let map = place.map {

                            Circle()
                                .frame(
                                    width: 3,
                                    height: 3
                                )
                                .foregroundStyle(
                                    CartographerTheme
                                        .textSecondary
                                )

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

                rowArrow
            }
            .padding(11)
            .background {

                RoundedRectangle(
                    cornerRadius: 20,
                    style: .continuous
                )
                .fill(.ultraThinMaterial)
            }
            .overlay {

                RoundedRectangle(
                    cornerRadius: 20,
                    style: .continuous
                )
                .stroke(
                    CartographerTheme.textSecondary
                        .opacity(0.08),
                    lineWidth: 1
                )
            }
            .shadow(
                color: .black.opacity(0.045),
                radius: 12,
                y: 5
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Empty State

private extension SearchView {

    var emptyState: some View {

        VStack(spacing: 18) {

            Spacer()
                .frame(height: 38)

            ZStack {

                Circle()
                    .fill(.ultraThinMaterial)
                    .frame(
                        width: 112,
                        height: 112
                    )

                Circle()
                    .fill(
                        CartographerTheme.primary
                            .opacity(0.07)
                    )
                    .frame(
                        width: 112,
                        height: 112
                    )

                Circle()
                    .stroke(
                        CartographerTheme.primary
                            .opacity(0.12),
                        lineWidth: 1
                    )
                    .frame(
                        width: 112,
                        height: 112
                    )

                Image(
                    systemName: "magnifyingglass"
                )
                .font(
                    .system(
                        size: 34,
                        weight: .medium
                    )
                )
                .foregroundStyle(
                    CartographerTheme.primary
                )
            }
            .shadow(
                color: .black.opacity(0.06),
                radius: 16,
                y: 7
            )

            VStack(spacing: 7) {

                Text("Nothing found")
                    .font(
                        .system(
                            size: 21,
                            weight: .bold,
                            design: .rounded
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textPrimary
                    )

                Text(
                    "No maps or places match\n“\(searchText)”."
                )
                .font(
                    .system(
                        size: 13,
                        weight: .regular
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
                .multilineTextAlignment(.center)
            }

            Button {

                withAnimation {

                    searchText = ""
                    selectedFilter = .all
                }

            } label: {

                HStack(spacing: 7) {

                    Image(
                        systemName: "xmark"
                    )

                    Text("Clear Search")
                }
                .font(
                    .system(
                        size: 12,
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.primary
                )
                .padding(
                    .horizontal,
                    18
                )
                .frame(height: 40)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
                .overlay {

                    Capsule()
                        .stroke(
                            CartographerTheme.primary
                                .opacity(0.15),
                            lineWidth: 1
                        )
                }
            }
            .buttonStyle(.plain)
        }
        .frame(
            maxWidth: .infinity
        )
    }
}

// MARK: - Category Icon

private extension SearchView {

    func categoryIcon(
        for category: String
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
            return "mappin"
        }
    }
}

// MARK: - Preview

#Preview("Search") {

    SearchPreview()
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

private struct SearchPreview: View {

    @Environment(\.modelContext)
    private var modelContext

    @State private var inserted = false

    var body: some View {

        NavigationStack {

            SearchView()
        }
        .task {

            guard !inserted else {
                return
            }

            inserted = true

            let kedarnath = MapModel(
                name: "Kedarnath Trip",
                placeCount: 2,
                routeCount: 1,
                thumbnailName: "KedarnathTrip",
                isPinned: true,
                isFavorite: true
            )

            let coffee = MapModel(
                name: "Coffee Shops I Love",
                placeCount: 1,
                routeCount: 0,
                thumbnailName: "CoffeeShops",
                isPinned: false,
                isFavorite: true
            )

            let temple = PlaceModel(
                name: "Kedarnath Temple",
                category: "Temple",
                notes:
                    "Beautiful Himalayan temple.",
                latitude: 30.7352,
                longitude: 79.0669,
                map: kedarnath
            )

            let viewpoint = PlaceModel(
                name: "Gaurikund",
                category: "Nature",
                notes:
                    "Starting point for the Kedarnath trek.",
                latitude: 30.6348,
                longitude: 79.0183,
                map: kedarnath
            )

            let cafe = PlaceModel(
                name: "Mountain Coffee",
                category: "Coffee",
                notes:
                    "Small cafe with a great view.",
                latitude: 23.0225,
                longitude: 72.5714,
                map: coffee
            )

            modelContext.insert(
                kedarnath
            )

            modelContext.insert(
                coffee
            )

            modelContext.insert(
                temple
            )

            modelContext.insert(
                viewpoint
            )

            modelContext.insert(
                cafe
            )

            do {

                try modelContext.save()

            } catch {

                print(
                    "❌ Preview save failed: \(error)"
                )
            }
        }
    }
}
