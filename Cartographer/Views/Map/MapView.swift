//
//  MapView.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 24/08/26.
//

import SwiftUI
import SwiftData
import MapKit
import CoreLocation

struct MapView: View {

    // MARK: - Properties

    let map: MapModel
    let focusedRoute: RouteModel?

    // MARK: - Environment

    @Environment(\.dismiss)
    private var dismiss

    // MARK: - Map State

    @State private var position: MapCameraPosition = .automatic
    @State private var currentRegion: MKCoordinateRegion?

    @State private var selectedCoordinate: CLLocationCoordinate2D?
    @State private var selectedPlace: PlaceModel?

    // MARK: - Search

    @State private var searchText = ""
    @State private var searchResults: [MKMapItem] = []
    @State private var isSearching = false
    @State private var searchTask: Task<Void, Never>?

    // MARK: - Sheets

    @State private var showMapStyleSheet = false
    @State private var showAddPlace = false
    @State private var showRoutes = false

    // MARK: - Settings

    @AppStorage("defaultMapStyle")
    private var defaultMapStyle = "standard"

    @AppStorage("showUserLocation")
    private var showUserLocation = true

    @AppStorage("realisticElevation")
    private var realisticElevation = true

    @AppStorage("showCompass")
    private var showCompass = true

    @State private var selectedMapStyle: MapStyleOption = .standard

    // MARK: - Location

    private let locationManager = CLLocationManager()

    // MARK: - Init

    init(
        map: MapModel,
        focusedRoute: RouteModel? = nil
    ) {
        self.map = map
        self.focusedRoute = focusedRoute
    }

    // MARK: - Computed Properties

    private var mapPlaces: [PlaceModel] {
        map.places
    }

    private var mapRoutes: [RouteModel] {
        map.routes
    }

    private var displayedRoutes: [RouteModel] {

        if let focusedRoute {
            return [focusedRoute]
        }

        return mapRoutes
    }

    // MARK: - Body

    var body: some View {

        ZStack {

            mapContent

            topControls

            searchResultsOverlay

            rightControls

            bottomControls
        }
        .ignoresSafeArea()
        .background(
            CartographerTheme.background
        )
        .toolbar(
            .hidden,
            for: .navigationBar
        )
        .toolbar(
            .hidden,
            for: .tabBar
        )

        // MARK: Map Style Sheet

        .sheet(
            isPresented: $showMapStyleSheet
        ) {
            MapStyleSheet(
                selectedStyle: $selectedMapStyle
            )
        }

        // MARK: Add Place

        .sheet(
            isPresented: $showAddPlace
        ) {

            if let coordinate = selectedCoordinate {

                AddPlaceView(
                    coordinate: coordinate,
                    map: map
                )
            }
        }

        // MARK: Routes

        .sheet(
            isPresented: $showRoutes
        ) {

            RouteListView(
                map: map
            )
        }

        // MARK: Setup

        .onAppear {
            setupMap()
        }

        // MARK: Search

        .onChange(
            of: searchText
        ) { _, newValue in

            searchTask?.cancel()

            let query =
                newValue.trimmingCharacters(
                    in: .whitespacesAndNewlines
                )

            guard !query.isEmpty else {

                searchResults = []
                isSearching = false

                return
            }

            searchTask = Task {

                do {

                    try await Task.sleep(
                        for: .milliseconds(350)
                    )

                    guard !Task.isCancelled else {
                        return
                    }

                    await performMapSearch(
                        query: query
                    )

                } catch {
                    // Search cancelled.
                }
            }
        }

        .onDisappear {
            searchTask?.cancel()
        }
    }
}

// MARK: - Map Content

private extension MapView {

    var mapContent: some View {

        MapReader { proxy in

            Map(
                position: $position
            ) {

                // =====================================================
                // USER LOCATION
                // =====================================================

                if showUserLocation {

                    UserAnnotation()
                }

                // =====================================================
                // ROUTES
                // =====================================================

                ForEach(
                    displayedRoutes,
                    id: \.id
                ) { route in

                    let sortedPoints =
                        route.points.sorted {
                            $0.order < $1.order
                        }

                    // -------------------------------------------------
                    // Route Line
                    // -------------------------------------------------

                    if sortedPoints.count >= 2 {

                        MapPolyline(
                            coordinates:
                                sortedPoints.map {
                                    CLLocationCoordinate2D(
                                        latitude:
                                            $0.latitude,
                                        longitude:
                                            $0.longitude
                                    )
                                }
                        )
                        .stroke(
                            CartographerTheme.primary,
                            lineWidth: 7
                        )

                        MapPolyline(
                            coordinates:
                                sortedPoints.map {
                                    CLLocationCoordinate2D(
                                        latitude:
                                            $0.latitude,
                                        longitude:
                                            $0.longitude
                                    )
                                }
                        )
                        .stroke(
                            .white.opacity(0.85),
                            lineWidth: 2
                        )
                    }

                    // -------------------------------------------------
                    // Route Point Markers
                    // -------------------------------------------------

                    ForEach(
                        Array(
                            sortedPoints.enumerated()
                        ),
                        id: \.element.id
                    ) { index, point in

                        let coordinate =
                            CLLocationCoordinate2D(
                                latitude:
                                    point.latitude,
                                longitude:
                                    point.longitude
                            )

                        Annotation(
                            routePointTitle(
                                index: index,
                                total:
                                    sortedPoints.count
                            ),
                            coordinate:
                                coordinate
                        ) {

                            routeMarker(
                                index: index,
                                total:
                                    sortedPoints.count
                            )
                        }
                    }
                }

                // =====================================================
                // SAVED PLACES
                // =====================================================

                ForEach(
                    mapPlaces,
                    id: \.id
                ) { place in

                    let coordinate =
                        CLLocationCoordinate2D(
                            latitude:
                                place.latitude,
                            longitude:
                                place.longitude
                        )

                    Annotation(
                        place.name,
                        coordinate:
                            coordinate
                    ) {

                        Button {

                            selectedPlace =
                                place

                            selectedCoordinate =
                                coordinate

                            RecentItemsManager.shared
                                .recordPlace(place)

                            withAnimation(
                                .easeInOut(
                                    duration: 0.4
                                )
                            ) {

                                position =
                                    .camera(
                                        MapCamera(
                                            centerCoordinate:
                                                coordinate,
                                            distance: 1200
                                        )
                                    )
                            }

                        } label: {

                            VStack(
                                spacing: 3
                            ) {

                                Image(
                                    systemName:
                                        categoryIcon(
                                            place.category
                                        )
                                )
                                .font(
                                    .system(
                                        size: 15,
                                        weight: .bold
                                    )
                                )
                                .foregroundStyle(
                                    .white
                                )
                                .frame(
                                    width: 38,
                                    height: 38
                                )
                                .background(
                                    categoryColor(
                                        place.category
                                    )
                                )
                                .clipShape(
                                    Circle()
                                )
                                .overlay {

                                    Circle()
                                        .stroke(
                                            .white,
                                            lineWidth: 2
                                        )
                                }
                                .shadow(
                                    color:
                                        .black.opacity(0.3),
                                    radius: 5,
                                    y: 2
                                )

                                Text(
                                    place.name
                                )
                                .font(
                                    .system(
                                        size: 11,
                                        weight: .semibold
                                    )
                                )
                                .foregroundStyle(
                                    CartographerTheme.textPrimary
                                )
                                .lineLimit(1)
                                .padding(
                                    .horizontal,
                                    6
                                )
                                .padding(
                                    .vertical,
                                    3
                                )
                                .background(
                                    .ultraThinMaterial
                                )
                                .clipShape(
                                    Capsule()
                                )
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }

                // =====================================================
                // SELECTED LOCATION
                // =====================================================

                if let selectedCoordinate {

                    Annotation(
                        "Selected Location",
                        coordinate:
                            selectedCoordinate
                    ) {

                        Image(
                            systemName:
                                "mappin.and.ellipse"
                        )
                        .font(
                            .system(
                                size: 28,
                                weight: .bold
                            )
                        )
                        .foregroundStyle(
                            CartographerTheme.destructive
                        )
                        .shadow(
                            color:
                                .black.opacity(0.35),
                            radius: 5,
                            y: 2
                        )
                    }
                }
            }

            // =========================================================
            // MAP STYLE
            // =========================================================

            .mapStyle(
                currentMapStyle
            )

            // =========================================================
            // MAP CONTROLS
            // =========================================================

            .mapControls {

                if showCompass {

                    MapCompass()
                }

                MapScaleView()
            }

            // =========================================================
            // CAMERA CHANGE
            // =========================================================

            .onMapCameraChange(
                frequency: .continuous
            ) { context in

                currentRegion =
                    context.region
            }

            // =========================================================
            // MAP TAP
            // =========================================================

            .simultaneousGesture(
                SpatialTapGesture()
                    .onEnded { value in

                        guard let coordinate =
                            proxy.convert(
                                value.location,
                                from: .local
                            )
                        else {
                            return
                        }

                        selectedCoordinate =
                            coordinate

                        selectedPlace = nil
                    }
            )
        }
    }
}

// MARK: - Route Marker

private extension MapView {

    func routePointTitle(
        index: Int,
        total: Int
    ) -> String {

        if index == 0 {
            return "Start Point"
        }

        if index == total - 1 {
            return "End Point"
        }

        return "Point \(index + 1)"
    }

    func routeMarker(
        index: Int,
        total: Int
    ) -> some View {

        let isStart =
            index == 0

        let isEnd =
            index == total - 1

        let markerColor: Color = {

            if isStart {
                return .green
            }

            if isEnd {
                return .red
            }

            return CartographerTheme.primary
        }()

        return ZStack {

            // Glow

            Circle()
                .fill(
                    markerColor
                )
                .blur(
                    radius: 8
                )
                .opacity(0.35)
                .frame(
                    width: 38,
                    height: 38
                )

            // Main circle

            Circle()
                .fill(
                    markerColor
                )
                .frame(
                    width: 42,
                    height: 42
                )

            // White border

            Circle()
                .stroke(
                    .white,
                    lineWidth: 3
                )
                .frame(
                    width: 42,
                    height: 42
                )

            // Icon / Number

            if isStart {

                Image(
                    systemName:
                        "play.fill"
                )
                .font(
                    .system(
                        size: 12,
                        weight: .bold
                    )
                )
                .foregroundStyle(
                    .white
                )

            } else if isEnd {

                Image(
                    systemName:
                        "flag.fill"
                )
                .font(
                    .system(
                        size: 13,
                        weight: .bold
                    )
                )
                .foregroundStyle(
                    .white
                )

            } else {

                Text(
                    "\(index + 1)"
                )
                .font(
                    .system(
                        size: 14,
                        weight: .bold
                    )
                )
                .foregroundStyle(
                    .white
                )
            }
        }
        .shadow(
            color:
                .black.opacity(0.3),
            radius: 6,
            y: 3
        )
    }
}

// MARK: - Top Controls

private extension MapView {

    var topControls: some View {

        VStack {

            HStack(
                spacing: 8
            ) {

                // -----------------------------------------------------
                // Back
                // -----------------------------------------------------

                Button {

                    dismiss()

                } label: {

                    Image(
                        systemName:
                            "chevron.left"
                    )
                    .font(
                        .system(
                            size: 17,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textPrimary
                    )
                    .frame(
                        width: 44,
                        height: 44
                    )
                    .background(
                        .ultraThinMaterial
                    )
                    .clipShape(
                        Circle()
                    )
                    .overlay {

                        Circle()
                            .stroke(
                                CartographerTheme.divider,
                                lineWidth: 0.8
                            )
                    }
                }
                .buttonStyle(.plain)

                // -----------------------------------------------------
                // Search
                // -----------------------------------------------------

                HStack(
                    spacing: 9
                ) {

                    Image(
                        systemName:
                            "magnifyingglass"
                    )
                    .font(
                        .system(
                            size: 16,
                            weight: .medium
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                    )

                    TextField(
                        "Search Maps",
                        text: $searchText
                    )
                    .font(
                        .system(
                            size: 16,
                            weight: .medium
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textPrimary
                    )
                    .textInputAutocapitalization(
                        .words
                    )
                    .autocorrectionDisabled()

                    if isSearching {

                        ProgressView()
                            .controlSize(.small)

                    } else if !searchText.isEmpty {

                        Button {

                            searchText = ""
                            searchResults = []

                        } label: {

                            Image(
                                systemName:
                                    "xmark.circle.fill"
                            )
                            .font(
                                .system(size: 17)
                            )
                            .foregroundStyle(
                                CartographerTheme.textSecondary
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(
                    .horizontal,
                    13
                )
                .frame(
                    height: 44
                )
                .background(
                    .ultraThinMaterial
                )
                .clipShape(
                    Capsule()
                )
                .overlay {

                    Capsule()
                        .stroke(
                            CartographerTheme.divider,
                            lineWidth: 0.8
                        )
                }

                // -----------------------------------------------------
                // Map Style
                // -----------------------------------------------------

                Button {

                    showMapStyleSheet = true

                } label: {

                    Image(
                        systemName:
                            mapStyleIcon
                    )
                    .font(
                        .system(
                            size: 17,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textPrimary
                    )
                    .frame(
                        width: 44,
                        height: 44
                    )
                    .background(
                        .ultraThinMaterial
                    )
                    .clipShape(
                        Circle()
                    )
                    .overlay {

                        Circle()
                            .stroke(
                                CartographerTheme.divider,
                                lineWidth: 0.8
                            )
                    }
                }
                .buttonStyle(.plain)
            }
            .padding(
                .horizontal,
                12
            )
            .padding(
                .top,
                52
            )

            Spacer()
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity,
            alignment: .top
        )
    }
}

// MARK: - Search Results

private extension MapView {

    @ViewBuilder
    var searchResultsOverlay: some View {

        if !searchResults.isEmpty &&
            !searchText.isEmpty {

            VStack {

                Spacer()
                    .frame(
                        height: 106
                    )

                HStack {

                    VStack(
                        alignment: .leading,
                        spacing: 0
                    ) {

                        ForEach(
                            Array(
                                searchResults
                                    .prefix(6)
                                    .enumerated()
                            ),
                            id: \.offset
                        ) { index, item in

                            Button {

                                selectSearchResult(
                                    item
                                )

                            } label: {

                                searchResultRow(
                                    item
                                )
                            }
                            .buttonStyle(.plain)

                            if index <
                                min(
                                    searchResults.count,
                                    6
                                ) - 1 {

                                Divider()
                                    .opacity(0.35)
                            }
                        }
                    }
                    .background(
                        .ultraThinMaterial
                    )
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
                            lineWidth: 0.8
                        )
                    }
                    .shadow(
                        color:
                            .black.opacity(0.18),
                        radius: 18,
                        y: 8
                    )

                    Spacer()
                }
                .padding(
                    .horizontal,
                    12
                )

                Spacer()
            }
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity,
                alignment: .top
            )
        }
    }

    func searchResultRow(
        _ item: MKMapItem
    ) -> some View {

        HStack(
            spacing: 12
        ) {

            Image(
                systemName:
                    "mappin.circle.fill"
            )
            .font(
                .system(
                    size: 24,
                    weight: .medium
                )
            )
            .foregroundStyle(
                CartographerTheme.primary
            )

            VStack(
                alignment: .leading,
                spacing: 3
            ) {

                Text(
                    item.name ??
                    "Unknown Place"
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
                .lineLimit(1)

                if let title =
                    item.placemark.title {

                    Text(title)
                        .font(
                            .system(
                                size: 12
                            )
                        )
                        .foregroundStyle(
                            CartographerTheme.textSecondary
                        )
                        .lineLimit(1)
                }
            }

            Spacer()

            Image(
                systemName:
                    "arrow.up.left"
            )
            .font(
                .system(size: 12)
            )
            .foregroundStyle(
                CartographerTheme.textSecondary
            )
        }
        .padding(
            .horizontal,
            15
        )
        .frame(
            height: 58
        )
        .contentShape(Rectangle())
    }
}

// MARK: - Right Controls

private extension MapView {

    var rightControls: some View {

        VStack {

            Spacer()

            HStack {

                Spacer()

                VStack(
                    spacing: 0
                ) {

                    // -------------------------------------------------
                    // Location
                    // -------------------------------------------------

                    Button {

                        requestUserLocation()

                    } label: {

                        Image(
                            systemName:
                                "location.fill"
                        )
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
                            width: 44,
                            height: 44
                        )
                    }
                    .buttonStyle(.plain)

                    Divider()
                        .frame(width: 24)
                        .opacity(0.45)

                    // -------------------------------------------------
                    // Zoom In
                    // -------------------------------------------------

                    Button {

                        zoomIn()

                    } label: {

                        Image(
                            systemName:
                                "plus"
                        )
                        .font(
                            .system(
                                size: 17,
                                weight: .medium
                            )
                        )
                        .foregroundStyle(
                            CartographerTheme.textPrimary
                        )
                        .frame(
                            width: 44,
                            height: 42
                        )
                    }
                    .buttonStyle(.plain)

                    Divider()
                        .frame(width: 24)
                        .opacity(0.45)

                    // -------------------------------------------------
                    // Zoom Out
                    // -------------------------------------------------

                    Button {

                        zoomOut()

                    } label: {

                        Image(
                            systemName:
                                "minus"
                        )
                        .font(
                            .system(
                                size: 17,
                                weight: .medium
                            )
                        )
                        .foregroundStyle(
                            CartographerTheme.textPrimary
                        )
                        .frame(
                            width: 44,
                            height: 42
                        )
                    }
                    .buttonStyle(.plain)
                }
                .background(
                    .ultraThinMaterial
                )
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
                        lineWidth: 0.8
                    )
                }
                .shadow(
                    color:
                        .black.opacity(0.18),
                    radius: 10,
                    y: 4
                )
                .padding(
                    .trailing,
                    12
                )
            }
            .padding(
                .bottom,
                150
            )
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
    }
}

// MARK: - Bottom Controls

private extension MapView {

    var bottomControls: some View {

        VStack {

            Spacer()

            HStack(
                spacing: 10
            ) {

                // -----------------------------------------------------
                // Routes
                // -----------------------------------------------------

                Button {

                    showRoutes = true

                } label: {

                    HStack(
                        spacing: 8
                    ) {

                        Image(
                            systemName:
                                "point.topleft.down.to.point.bottomright.curvepath"
                        )

                        Text("Routes")
                    }
                    .font(
                        .system(
                            size: 15,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textPrimary
                    )
                    .padding(
                        .horizontal,
                        16
                    )
                    .frame(
                        height: 48
                    )
                    .background(
                        .ultraThinMaterial
                    )
                    .clipShape(
                        Capsule()
                    )
                    .overlay {

                        Capsule()
                            .stroke(
                                CartographerTheme.divider,
                                lineWidth: 0.8
                            )
                    }
                }
                .buttonStyle(.plain)

                // -----------------------------------------------------
                // Add Place
                // -----------------------------------------------------

                Button {

                    guard selectedCoordinate != nil
                    else {
                        return
                    }

                    showAddPlace = true

                } label: {

                    HStack(
                        spacing: 8
                    ) {

                        Image(
                            systemName:
                                "plus"
                        )

                        Text("Add Place")
                    }
                    .font(
                        .system(
                            size: 15,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(
                        .white
                    )
                    .padding(
                        .horizontal,
                        18
                    )
                    .frame(
                        height: 48
                    )
                    .background(
                        CartographerTheme.primary
                    )
                    .clipShape(
                        Capsule()
                    )
                    .shadow(
                        color:
                            CartographerTheme.primary
                                .opacity(0.3),
                        radius: 10,
                        y: 4
                    )
                }
                .buttonStyle(.plain)
                .opacity(
                    selectedCoordinate == nil
                    ? 0.55
                    : 1.0
                )
            }
            .padding(
                .horizontal,
                12
            )
            .padding(
                .bottom,
                28
            )
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity,
            alignment: .bottom
        )
    }
}

// MARK: - Search Logic

private extension MapView {

    func performMapSearch(
        query: String
    ) async {

        await MainActor.run {

            isSearching = true
        }

        let request =
            MKLocalSearch.Request()

        request.naturalLanguageQuery =
            query

        request.region =
            currentRegion ??
            fallbackRegion

        request.resultTypes = [
            .pointOfInterest,
            .address
        ]

        do {

            let response =
                try await MKLocalSearch(
                    request: request
                )
                .start()

            guard !Task.isCancelled
            else {
                return
            }

            await MainActor.run {

                searchResults =
                    response.mapItems

                isSearching = false
            }

        } catch {

            await MainActor.run {

                searchResults = []
                isSearching = false
            }
        }
    }

    func selectSearchResult(
        _ item: MKMapItem
    ) {

        let coordinate =
            item.placemark.coordinate

        selectedCoordinate =
            coordinate

        selectedPlace = nil

        withAnimation(
            .easeInOut(
                duration: 0.45
            )
        ) {

            position =
                .camera(
                    MapCamera(
                        centerCoordinate:
                            coordinate,
                        distance: 1200
                    )
                )
        }

        searchText = ""
        searchResults = []
    }
}

// MARK: - Zoom

private extension MapView {

    func zoomIn() {

        let region =
            currentRegion ??
            fallbackRegion

        let newRegion =
            MKCoordinateRegion(
                center:
                    region.center,
                span:
                    MKCoordinateSpan(
                        latitudeDelta:
                            max(
                                region.span.latitudeDelta
                                    * 0.55,
                                0.001
                            ),
                        longitudeDelta:
                            max(
                                region.span.longitudeDelta
                                    * 0.55,
                                0.001
                            )
                    )
            )

        withAnimation(
            .easeInOut(
                duration: 0.35
            )
        ) {

            position =
                .region(
                    newRegion
                )
        }
    }

    func zoomOut() {

        let region =
            currentRegion ??
            fallbackRegion

        let newRegion =
            MKCoordinateRegion(
                center:
                    region.center,
                span:
                    MKCoordinateSpan(
                        latitudeDelta:
                            min(
                                region.span.latitudeDelta
                                    * 1.8,
                                180
                            ),
                        longitudeDelta:
                            min(
                                region.span.longitudeDelta
                                    * 1.8,
                                180
                            )
                    )
            )

        withAnimation(
            .easeInOut(
                duration: 0.35
            )
        ) {

            position =
                .region(
                    newRegion
                )
        }
    }
}

// MARK: - Location

private extension MapView {

    func requestUserLocation() {

        locationManager
            .requestWhenInUseAuthorization()

        withAnimation(
            .easeInOut(
                duration: 0.45
            )
        ) {

            position =
                .userLocation(
                    followsHeading: false,
                    fallback:
                        .region(
                            fallbackRegion
                        )
                )
        }
    }
}

// MARK: - Setup

private extension MapView {

    func setupMap() {

        selectedMapStyle =
            MapStyleOption(
                rawValue:
                    defaultMapStyle
            ) ?? .standard

        // IMPORTANT:
        // If this MapView was opened from RouteDetailView,
        // always focus on that route.

        if let focusedRoute {

            focusOnRoute(
                focusedRoute
            )

            return
        }

        position =
            .region(
                fallbackRegion
            )
    }

    func focusOnRoute(
        _ route: RouteModel
    ) {

        let points =
            route.points.sorted {
                $0.order < $1.order
            }

        guard !points.isEmpty
        else {

            position =
                .region(
                    fallbackRegion
                )

            return
        }

        let coordinates =
            points.map {

                CLLocationCoordinate2D(
                    latitude:
                        $0.latitude,
                    longitude:
                        $0.longitude
                )
            }

        position =
            .region(
                region(
                    from: coordinates
                )
            )
    }
}

// MARK: - Fallback Region

private extension MapView {

    var fallbackRegion: MKCoordinateRegion {

        // -------------------------------------------------------------
        // Places first
        // -------------------------------------------------------------

        if !mapPlaces.isEmpty {

            let coordinates =
                mapPlaces.map {

                    CLLocationCoordinate2D(
                        latitude:
                            $0.latitude,
                        longitude:
                            $0.longitude
                    )
                }

            return region(
                from: coordinates
            )
        }

        // -------------------------------------------------------------
        // Routes
        // -------------------------------------------------------------

        let routePoints =
            mapRoutes.flatMap {
                $0.points
            }

        if !routePoints.isEmpty {

            let coordinates =
                routePoints.map {

                    CLLocationCoordinate2D(
                        latitude:
                            $0.latitude,
                        longitude:
                            $0.longitude
                    )
                }

            return region(
                from: coordinates
            )
        }

        // -------------------------------------------------------------
        // India fallback
        // -------------------------------------------------------------

        return MKCoordinateRegion(
            center:
                CLLocationCoordinate2D(
                    latitude:
                        20.5937,
                    longitude:
                        78.9629
                ),
            span:
                MKCoordinateSpan(
                    latitudeDelta:
                        20,
                    longitudeDelta:
                        20
                )
        )
    }

    func region(
        from coordinates:
            [CLLocationCoordinate2D]
    ) -> MKCoordinateRegion {

        guard !coordinates.isEmpty
        else {

            return fallbackIndiaRegion
        }

        let latitudes =
            coordinates.map {
                $0.latitude
            }

        let longitudes =
            coordinates.map {
                $0.longitude
            }

        guard
            let minLatitude =
                latitudes.min(),
            let maxLatitude =
                latitudes.max(),
            let minLongitude =
                longitudes.min(),
            let maxLongitude =
                longitudes.max()
        else {

            return fallbackIndiaRegion
        }

        let center =
            CLLocationCoordinate2D(
                latitude:
                    (minLatitude + maxLatitude) / 2,
                longitude:
                    (minLongitude + maxLongitude) / 2
            )

        let latitudeDifference =
            maxLatitude - minLatitude

        let longitudeDifference =
            maxLongitude - minLongitude

        let latitudeDelta =
            max(
                latitudeDifference * 1.8,
                0.01
            )

        let longitudeDelta =
            max(
                longitudeDifference * 1.8,
                0.01
            )

        return MKCoordinateRegion(
            center:
                center,
            span:
                MKCoordinateSpan(
                    latitudeDelta:
                        latitudeDelta,
                    longitudeDelta:
                        longitudeDelta
                )
        )
    }

    var fallbackIndiaRegion:
        MKCoordinateRegion {

        MKCoordinateRegion(
            center:
                CLLocationCoordinate2D(
                    latitude:
                        20.5937,
                    longitude:
                        78.9629
                ),
            span:
                MKCoordinateSpan(
                    latitudeDelta:
                        20,
                    longitudeDelta:
                        20
                )
        )
    }
}

// MARK: - Map Style

private extension MapView {

    var currentMapStyle: MapStyle {

        switch selectedMapStyle {

        case .standard:

            return .standard(
                elevation:
                    realisticElevation
                    ? .realistic
                    : .flat
            )

        case .satellite:

            return .imagery(
                elevation:
                    realisticElevation
                    ? .realistic
                    : .flat
            )

        case .hybrid:

            return .hybrid(
                elevation:
                    realisticElevation
                    ? .realistic
                    : .flat
            )
        }
    }

    var mapStyleIcon: String {

        switch selectedMapStyle {

        case .standard:
            return "map"

        case .satellite:
            return "globe.americas.fill"

        case .hybrid:
            return "square.3.layers.3d"
        }
    }
}

// MARK: - Category

private extension MapView {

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
            return "mappin"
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
            return .pink

        case "shopping":
            return .blue

        case "travel":
            return .cyan

        case "work":
            return .indigo

        default:
            return CartographerTheme.primary
        }
    }
}

// MARK: - Map Style Option
//
// IMPORTANT:
// Keep this enum ONLY ONCE in the project.
// If you already have MapStyleOption.swift,
// remove this enum from this file.

enum MapStyleOption:
    String,
    CaseIterable,
    Identifiable {

    case standard
    case satellite
    case hybrid

    var id: String {
        rawValue
    }

    var title: String {

        switch self {

        case .standard:
            return "Standard"

        case .satellite:
            return "Satellite"

        case .hybrid:
            return "Hybrid"
        }
    }

    var icon: String {

        switch self {

        case .standard:
            return "map"

        case .satellite:
            return "globe.americas.fill"

        case .hybrid:
            return "square.3.layers.3d"
        }
    }
}

// MARK: - Preview

#Preview("Map View") {

    let previewMap =
        MapModel(
            name:
                "Kedarnath Trip",
            placeCount:
                3,
            routeCount:
                1,
            thumbnailName:
                "",
            isPinned:
                true,
            isFavorite:
                true
        )

    let temple =
        PlaceModel(
            name:
                "Kedarnath Temple",
            category:
                "Temple",
            notes:
                "Kedarnath Temple",
            latitude:
                30.7352,
            longitude:
                79.0669,
            isFavorite:
                true,
            map:
                previewMap
        )

    let market =
        PlaceModel(
            name:
                "Kedarnath Market",
            category:
                "Shopping",
            notes:
                "Local market",
            latitude:
                30.7358,
            longitude:
                79.0678,
            map:
                previewMap
        )

    let valley =
        PlaceModel(
            name:
                "Kedarnath Valley",
            category:
                "Nature",
            notes:
                "Beautiful mountain valley",
            latitude:
                30.7342,
            longitude:
                79.0690,
            map:
                previewMap
        )

    previewMap.places = [
        temple,
        market,
        valley
    ]

    let route =
        RouteModel(
            name:
                "Kedarnath Walking Route",
            distance:
                2.4,
            estimatedTime:
                45,
            map:
                previewMap
        )

    let point1 =
        RoutePointModel(
            latitude:
                30.7352,
            longitude:
                79.0669,
            order:
                0,
            route:
                route
        )

    let point2 =
        RoutePointModel(
            latitude:
                30.7358,
            longitude:
                79.0678,
            order:
                1,
            route:
                route
        )

    let point3 =
        RoutePointModel(
            latitude:
                30.7342,
            longitude:
                79.0690,
            order:
                2,
            route:
                route
        )

    route.points = [
        point1,
        point2,
        point3
    ]

    previewMap.routes = [
        route
    ]

    return MapView(
        map:
            previewMap,
        focusedRoute:
            route
    )
}
