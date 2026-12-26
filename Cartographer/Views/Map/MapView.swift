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
    @FocusState private var searchPresented: Bool
    @State private var searchTask: Task<Void, Never>?

    // MARK: - Sheets

    @State private var showMapStyleSheet = false
    @State private var showAddPlace = false
    @State private var showRoutes = false
    @State private var showShare = false
    @State private var showLocationAlert = false
    @State private var overlapping: [PlaceModel] = []
    @State private var suggestedName = ""
    @State private var visibleCamera: MKMapCamera?
    @State private var viewport = CGSize(width: 390, height: 844)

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

    @State private var locationManager = CLLocationManager()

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
            mapContent.ignoresSafeArea()
            if searchPresented {
                Color.clear.contentShape(Rectangle()).onTapGesture { finishSearch() }
            } else {
                rightControls
                bottomControls
            }
        }
        .overlay(alignment: .top) {
            VStack(spacing: 8) {
                Text(map.name)
                    .font(.headline)
                    .lineLimit(1)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 7)
                    .glassEffect(.regular, in: Capsule())
                    .accessibilityAddTraits(.isHeader)
                if searchPresented && !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    searchMatches
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 6)
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            if focusedRoute != nil {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
            ToolbarItem(placement: .principal) {
                mapSearchField
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("Map style", systemImage: selectedMapStyle.icon) { finishSearch(); showMapStyleSheet = true }
            }
        }
        .confirmationDialog("Choose a place", isPresented: Binding(
            get: { !overlapping.isEmpty }, set: { if !$0 { overlapping = [] } }
        ), titleVisibility: .visible) {
            ForEach(overlapping, id: \.id) { place in
                Button(place.name) { selectedCoordinate = nil; selectedPlace = place }
            }
        }
        .sheet(item: $selectedPlace) { place in
            PlaceDetailView(place: place).presentationDetents([.medium, .large])
        }
        .alert("Location access is off", isPresented: $showLocationAlert) {
            Button("Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
            }
            Button("Cancel", role: .cancel) {}
        } message: { Text("Allow location access in Settings to find yourself on the map.") }
        .sheet(isPresented: $showShare) {
            ShareMapView(map: map, region: currentRegion ?? fallbackRegion, size: viewport,
                         style: selectedMapStyle, routes: displayedRoutes, camera: visibleCamera)
        }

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
            isPresented: $showAddPlace, onDismiss: { selectedCoordinate = nil; suggestedName = "" }
        ) {

            if let coordinate = selectedCoordinate {

                AddPlaceView(
                    coordinate: coordinate,
                    map: map, suggestedName: suggestedName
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

            isSearching = true
            searchResults = []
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

private extension MapView {
    var mapSearchField: some View {
        HStack(spacing: 7) {
            Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
            TextField("Search Maps", text: $searchText)
                .focused($searchPresented)
                .textFieldStyle(.plain)
                .submitLabel(.search)
                .autocorrectionDisabled()
                .onSubmit {
                    if let first = searchResults.first { selectSearchResult(first) }
                }
            if searchPresented {
                Button("Cancel search", systemImage: "xmark.circle.fill") { finishSearch() }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
            }
        }
        .font(.body)
        .padding(.horizontal, 14)
        .frame(maxWidth: 540, minHeight: 44)
        .glassEffect(.regular, in: Capsule())
    }

    func finishSearch() {
        searchPresented = false
        searchText = ""
        searchResults = []
        searchTask?.cancel()
    }

    @ViewBuilder var searchMatches: some View {
        Group {
            if isSearching {
                ProgressView("Searching…").padding()
            } else if searchResults.isEmpty {
                Text("No places found").foregroundStyle(.secondary).padding()
            } else {
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(Array(searchResults.prefix(8).enumerated()), id: \.offset) { index, item in
                            if index > 0 { Divider().padding(.leading, 48) }
                            Button { selectSearchResult(item) } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: "mappin.circle.fill").foregroundStyle(.tint)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(item.name ?? "Place").lineLimit(1)
                                        if let address = item.address?.fullAddress {
                                            Text(address).font(.caption).lineLimit(1).foregroundStyle(.secondary)
                                        }
                                    }
                                    Spacer()
                                }
                                .padding(.horizontal, 14)
                                .frame(minHeight: 60)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .frame(maxHeight: min(360, CGFloat(searchResults.count) * 61))
            }
        }
        .frame(maxWidth: 540)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
    }

    var mapContent: some View {
        CollectionMap(pins: mapPlaces.map { MapPin($0) }, paths: displayedRoutes.map { MapPath($0) },
                      position: position, style: selectedMapStyle, realistic: realisticElevation,
                      compass: showCompass, user: showUserLocation, selection: selectedCoordinate,
                      onRegion: { currentRegion = $0; viewport = $1; visibleCamera = $2 },
                      onSelect: { id in
                          selectedCoordinate = nil
                          selectedPlace = mapPlaces.first { $0.id == id }
                      },
                      onTap: { suggestedName = ""; selectedCoordinate = $0 },
                      onOverlap: { ids in overlapping = mapPlaces.filter { ids.contains($0.id) } })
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
                    Button { showShare = true } label: {
                        Image(systemName: "square.and.arrow.up").frame(width: 44, height: 44)
                    }.accessibilityLabel("Share map")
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

                    if selectedCoordinate == nil {
                        selectedCoordinate = (currentRegion ?? fallbackRegion).center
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
                .accessibilityHint("Adds a pin at the selected location or map center")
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
            guard !Task.isCancelled else { return }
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
            item.location.coordinate
        selectedCoordinate = coordinate
        searchPresented = false
        suggestedName = item.name ?? ""
        showAddPlace = true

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

        if [.denied, .restricted].contains(locationManager.authorizationStatus) {
            showLocationAlert = true
            return
        }
        showUserLocation = true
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
        let coordinates = mapPlaces.map { MapPin($0).coordinate } +
            mapRoutes.flatMap { MapPath($0).points.map(\.coordinate) }
        if !coordinates.isEmpty { return region(from: coordinates) }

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
                        min(latitudeDelta, 170),
                    longitudeDelta:
                        min(longitudeDelta, 359)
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
