//
//  CreateRouteView.swift
//  Cartographer
//
//  Created by Pruthvi Luhar
//

import SwiftUI
import SwiftData
import MapKit
import CoreLocation

struct CreateRouteView: View {

    // MARK: - Environment

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    // MARK: - Input

    let map: MapModel

    // MARK: - Route

    @State private var routeName = ""

    @State private var points:
        [CLLocationCoordinate2D] = []

    // MARK: - Camera

    @State private var cameraPosition:
        MapCameraPosition = .automatic

    @State private var currentRegion:
        MKCoordinateRegion?

    // MARK: - Point Mode

    @State private var isAddingPoint = false

    @State private var showingClearAlert = false

    // MARK: - Search

    @State private var searchText = ""

    @State private var searchResults:
        [MKMapItem] = []

    @State private var isSearching = false

    @State private var selectedSearchCoordinate:
        CLLocationCoordinate2D?

    // MARK: - Map Style

    @State private var selectedMapStyle:
        MapStyleOption = .standard

    @State private var showingMapStyleSheet = false

    @AppStorage("realisticElevation")
    private var realisticElevation = true

    @AppStorage("defaultMapStyle")
    private var defaultMapStyle = "standard"

    // MARK: - Computed Properties

    private var routeDistance: Double {

        guard points.count >= 2 else {
            return 0
        }

        var totalDistance:
            CLLocationDistance = 0

        for index in 1..<points.count {

            let first = CLLocation(
                latitude:
                    points[index - 1].latitude,
                longitude:
                    points[index - 1].longitude
            )

            let second = CLLocation(
                latitude:
                    points[index].latitude,
                longitude:
                    points[index].longitude
            )

            totalDistance +=
                first.distance(
                    from: second
                )
        }

        return totalDistance
    }

    private var routeDistanceText: String {

        if routeDistance < 1000 {

            return "\(Int(routeDistance)) m"
        }

        return String(
            format: "%.2f km",
            routeDistance / 1000
        )
    }

    private var estimatedTime: Double {

        guard routeDistance > 0 else {
            return 0
        }

        // Approximately 5 km/h walking speed.
        return routeDistance / 1.4
    }

    private var estimatedTimeText: String {

        guard estimatedTime > 0 else {
            return "--"
        }

        let totalMinutes =
            Int(estimatedTime / 60)

        if totalMinutes < 60 {

            return "\(totalMinutes) min"
        }

        let hours =
            totalMinutes / 60

        let minutes =
            totalMinutes % 60

        if minutes == 0 {

            return "\(hours) hr"
        }

        return "\(hours) hr \(minutes) min"
    }

    private var canSave: Bool {

        !routeName
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            )
            .isEmpty
        &&
        points.count >= 2
    }

    // MARK: - Body

    var body: some View {

        VStack(spacing: 0) {

            header

            mapSection

            routeInformation

            saveButton
        }
        .background(
            CartographerTheme.background
        )
        .navigationBarBackButtonHidden(true)

        // MARK: Map Style Sheet

        .sheet(
            isPresented:
                $showingMapStyleSheet
        ) {

            MapStyleSheet(
                selectedStyle:
                    $selectedMapStyle
            )
            .presentationDetents(
                [.medium]
            )
        }

        // MARK: Clear Alert

        .alert(
            "Clear Route?",
            isPresented:
                $showingClearAlert
        ) {

            Button(
                "Cancel",
                role: .cancel
            ) {}

            Button(
                "Clear",
                role: .destructive
            ) {

                points.removeAll()

                selectedSearchCoordinate =
                    nil

                isAddingPoint = false
            }

        } message: {

            Text(
                "All route points will be removed."
            )
        }

        // MARK: Setup

        .onAppear {

            setupMap()
        }
    }
}

// MARK: - Header

private extension CreateRouteView {

    var header: some View {

        HStack {

            Button {

                dismiss()

            } label: {

                Image(
                    systemName:
                        "xmark"
                )
                .font(
                    .system(
                        size: 16,
                        weight: .bold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )
                .frame(
                    width: 42,
                    height: 42
                )
                .background(
                    CartographerTheme.cardBackground
                )
                .clipShape(
                    Circle()
                )
                .overlay {

                    Circle()
                        .stroke(
                            CartographerTheme.divider,
                            lineWidth: 1
                        )
                }
            }
            .buttonStyle(.plain)

            Spacer()

            VStack(spacing: 3) {

                Text(
                    "Create Route"
                )
                .font(
                    .title3.weight(
                        .bold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )

                Text(
                    map.name
                )
                .font(
                    .caption
                )
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
            }

            Spacer()

            Color.clear
                .frame(
                    width: 42,
                    height: 42
                )
        }
        .padding(
            .horizontal,
            20
        )
        .padding(
            .vertical,
            10
        )
    }
}

// MARK: - Map

private extension CreateRouteView {

    var mapSection: some View {

        MapReader { proxy in

            ZStack {

                Map(
                    position:
                        $cameraPosition
                ) {

                    // MARK: User

                    UserAnnotation()

                    // MARK: Route Line

                    if points.count >= 2 {

                        MapPolyline(
                            coordinates:
                                points
                        )
                        .stroke(
                            CartographerTheme.primary,
                            lineWidth: 6
                        )

                        MapPolyline(
                            coordinates:
                                points
                        )
                        .stroke(
                            .white.opacity(0.85),
                            lineWidth: 2
                        )
                    }

                    // MARK: Route Points

                    ForEach(
                        Array(
                            points.enumerated()
                        ),
                        id: \.offset
                    ) { index, coordinate in

                        Annotation(
                            routePointTitle(
                                index
                            ),
                            coordinate:
                                coordinate
                        ) {

                            routePointMarker(
                                index:
                                    index
                            )
                        }
                    }

                    // MARK: Search Location

                    if let coordinate =
                        selectedSearchCoordinate {

                        Annotation(
                            "Selected Location",
                            coordinate:
                                coordinate
                        ) {

                            searchLocationMarker
                        }
                    }
                }

                // MARK: Map Style

                .mapStyle(
                    currentMapStyle
                )

                // IMPORTANT:
                // Do not continuously assign
                // currentRegion here.
                //
                // This prevents the map camera
                // from fighting zoom buttons.

                .onMapCameraChange(
                    frequency: .onEnd
                ) { context in

                    currentRegion =
                        context.region
                }

                // MARK: Tap Map

                .simultaneousGesture(

                    SpatialTapGesture()
                        .onEnded { value in

                            guard isAddingPoint
                            else {
                                return
                            }

                            guard let coordinate =
                                proxy.convert(
                                    value.location,
                                    from: .local
                                )
                            else {
                                return
                            }

                            addPoint(
                                coordinate
                            )
                        }
                )

                // MARK: Overlay

                VStack(
                    spacing: 10
                ) {

                    searchBar

                    if isSearching ||
                        !searchResults.isEmpty {

                        searchResultsView
                    }

                    Spacer()

                    if isAddingPoint {

                        addPointHint
                    }

                    HStack {

                        Spacer()

                        mapZoomControls
                    }
                }
                .padding(
                    .horizontal,
                    12
                )
                .padding(
                    .top,
                    12
                )
                .padding(
                    .bottom,
                    12
                )
            }
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 24,
                    style: .continuous
                )
            )
        }
        .padding(
            .horizontal,
            12
        )
        .frame(
            maxWidth: .infinity,
            minHeight: 400,
            maxHeight: 520
        )
    }
}

// MARK: - Search

private extension CreateRouteView {

    var searchBar: some View {

        HStack(
            spacing: 10
        ) {

            Image(
                systemName:
                    "magnifyingglass"
            )
            .font(
                .system(
                    size: 16,
                    weight: .semibold
                )
            )
            .foregroundStyle(
                CartographerTheme.textSecondary
            )

            TextField(
                "Search places",
                text:
                    $searchText
            )
            .textInputAutocapitalization(
                .words
            )
            .autocorrectionDisabled()
            .submitLabel(
                .search
            )
            .foregroundStyle(
                CartographerTheme.textPrimary
            )
            .tint(
                CartographerTheme.primary
            )
            .onSubmit {

                performSearch()
            }

            if isSearching {

                ProgressView()
                    .controlSize(
                        .small
                    )

            } else if !searchText.isEmpty {

                Button {

                    searchText = ""

                    searchResults.removeAll()

                    selectedSearchCoordinate =
                        nil

                } label: {

                    Image(
                        systemName:
                            "xmark.circle.fill"
                    )
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                    )
                }
                .buttonStyle(
                    .plain
                )

            } else {

                Button {

                    performSearch()

                } label: {

                    Image(
                        systemName:
                            "arrow.right.circle.fill"
                    )
                    .font(
                        .system(
                            size: 22
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.primary
                    )
                }
                .buttonStyle(
                    .plain
                )
            }
        }
        .padding(
            .horizontal,
            14
        )
        .frame(
            height: 48
        )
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
                Color.white.opacity(0.25),
                lineWidth: 0.8
            )
        }
        .shadow(
            color:
                .black.opacity(0.12),
            radius: 12,
            y: 5
        )
    }

    var searchResultsView: some View {

        VStack(
            spacing: 0
        ) {

            if isSearching {

                HStack(
                    spacing: 10
                ) {

                    ProgressView()

                    Text(
                        "Searching Apple Maps..."
                    )
                    .font(
                        .subheadline.weight(
                            .medium
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                    )

                    Spacer()
                }
                .padding(
                    14
                )

            } else {

                ScrollView(
                    .vertical,
                    showsIndicators: false
                ) {

                    LazyVStack(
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
                            .buttonStyle(
                                .plain
                            )

                            if index <
                                min(
                                    searchResults.count,
                                    6
                                ) - 1 {

                                Divider()
                                    .padding(
                                        .leading,
                                        56
                                    )
                            }
                        }
                    }
                }
            }
        }
        .frame(
            maxHeight: 240
        )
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
                Color.white.opacity(0.22),
                lineWidth: 0.8
            )
        }
        .shadow(
            color:
                .black.opacity(0.15),
            radius: 16,
            y: 7
        )
    }

    func searchResultRow(
        _ item: MKMapItem
    ) -> some View {

        HStack(
            spacing: 11
        ) {

            Image(
                systemName:
                    searchResultIcon(
                        item
                    )
            )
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
                width: 38,
                height: 38
            )
            .background(
                CartographerTheme.primary
                    .opacity(0.12)
            )
            .clipShape(
                Circle()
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
                    .subheadline.weight(
                        .semibold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )
                .lineLimit(
                    1
                )

                Text(
                    addressForMapItem(
                        item
                    )
                )
                .font(
                    .caption
                )
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
                .lineLimit(
                    2
                )
            }

            Spacer()

            Image(
                systemName:
                    "chevron.right"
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
        .padding(
            .horizontal,
            12
        )
        .padding(
            .vertical,
            9
        )
    }
}

// MARK: - Search Functions

private extension CreateRouteView {

    func performSearch() {

        let query =
            searchText.trimmingCharacters(
                in: .whitespacesAndNewlines
            )

        guard !query.isEmpty else {
            return
        }

        isSearching = true

        searchResults.removeAll()

        let request =
            MKLocalSearch.Request()

        request.naturalLanguageQuery =
            query

        request.resultTypes = [
            .pointOfInterest,
            .address
        ]

        request.region =
            currentRegion ??
            defaultSearchRegion()

        Task {

            do {

                let response =
                    try await MKLocalSearch(
                        request:
                            request
                    )
                    .start()

                guard
                    !Task.isCancelled
                else {
                    return
                }

                await MainActor.run {

                    searchResults =
                        Array(
                            response.mapItems
                                .prefix(6)
                        )

                    isSearching = false
                }

            } catch {

                await MainActor.run {

                    searchResults = []

                    isSearching = false
                }
            }
        }
    }

    func selectSearchResult(
        _ item: MKMapItem
    ) {

        guard let coordinate =
            item.placemark.location?
                .coordinate
        else {
            return
        }

        selectedSearchCoordinate =
            coordinate

        let region =
            MKCoordinateRegion(
                center:
                    coordinate,
                span:
                    MKCoordinateSpan(
                        latitudeDelta:
                            0.012,
                        longitudeDelta:
                            0.012
                    )
            )

        currentRegion =
            region

        withAnimation(
            .easeInOut(
                duration: 0.5
            )
        ) {

            cameraPosition =
                .region(
                    region
                )
        }

        searchText = ""

        searchResults.removeAll()

        isSearching = false

        // Automatically enter
        // point placement mode.
        isAddingPoint = true
    }

    func addressForMapItem(
        _ item: MKMapItem
    ) -> String {

        let placemark =
            item.placemark

        var components:
            [String] = []

        if let number =
            placemark.subThoroughfare,
           let street =
            placemark.thoroughfare {

            components.append(
                "\(number) \(street)"
            )

        } else if let street =
                    placemark.thoroughfare {

            components.append(
                street
            )
        }

        if let locality =
            placemark.locality {

            components.append(
                locality
            )
        }

        if let state =
            placemark.administrativeArea {

            components.append(
                state
            )
        }

        if components.isEmpty {

            return "Location"
        }

        return components.joined(
            separator: ", "
        )
    }

    func searchResultIcon(
        _ item: MKMapItem
    ) -> String {

        guard let category =
            item.pointOfInterestCategory
        else {

            return "mappin.and.ellipse"
        }

        switch category {

        case .restaurant:
            return "fork.knife"

        case .cafe:
            return "cup.and.saucer.fill"

        case .hotel:
            return "bed.double.fill"

        case .park:
            return "leaf.fill"

        case .museum:
            return "building.columns.fill"

        case .store:
            return "bag.fill"

        case .airport:
            return "airplane"

        case .hospital:
            return "cross.case.fill"

        case .school:
            return "graduationcap.fill"

        case .gasStation:
            return "fuelpump.fill"

        case .pharmacy:
            return "cross.fill"

        default:
            return "mappin.and.ellipse"
        }
    }
}

// MARK: - Point Management

private extension CreateRouteView {

    func addPoint(
        _ coordinate:
            CLLocationCoordinate2D
    ) {

        points.append(
            coordinate
        )

        selectedSearchCoordinate =
            nil

        isAddingPoint = false
    }

    func routePointTitle(
        _ index: Int
    ) -> String {

        if index == 0 {
            return "Start"
        }

        if index ==
            points.count - 1 {

            return "End"
        }

        return "Point \(index + 1)"
    }

    func routePointMarker(
        index: Int
    ) -> some View {

        let isStart =
            index == 0

        let isEnd =
            index ==
            points.count - 1 &&
            points.count > 1

        return ZStack {

            Circle()
                .fill(
                    isStart
                    ? .green
                    : isEnd
                    ? .red
                    : CartographerTheme.primary
                )
                .frame(
                    width: 36,
                    height: 36
                )

            Circle()
                .stroke(
                    .white,
                    lineWidth: 3
                )
                .frame(
                    width: 36,
                    height: 36
                )

            if isStart {

                Image(
                    systemName:
                        "flag.fill"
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

            } else if isEnd {

                Image(
                    systemName:
                        "flag.checkered"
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

            } else {

                Text(
                    "\(index + 1)"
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
            }
        }
        .shadow(
            color:
                .black.opacity(0.25),
            radius: 5,
            y: 2
        )
    }

    var searchLocationMarker: some View {

        ZStack {

            Circle()
                .fill(
                    CartographerTheme.primary
                )
                .frame(
                    width: 42,
                    height: 42
                )

            Image(
                systemName:
                    "mappin"
            )
            .font(
                .system(
                    size: 19,
                    weight: .bold
                )
            )
            .foregroundStyle(
                .white
            )
        }
        .overlay {

            Circle()
                .stroke(
                    .white,
                    lineWidth: 3
                )
        }
        .shadow(
            color:
                CartographerTheme.primary
                    .opacity(0.35),
            radius: 8,
            y: 4
        )
    }

    var addPointHint: some View {

        HStack(
            spacing: 8
        ) {

            Image(
                systemName:
                    "hand.tap.fill"
            )

            Text(
                "Tap anywhere on the map to add a point"
            )
            .font(
                .subheadline.weight(
                    .semibold
                )
            )
        }
        .foregroundStyle(
            CartographerTheme.textPrimary
        )
        .padding(
            .horizontal,
            16
        )
        .padding(
            .vertical,
            11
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
}

// MARK: - Zoom

private extension CreateRouteView {

    var mapZoomControls: some View {

        VStack(
            spacing: 0
        ) {

            // MARK: Map Style

            Button {

                showingMapStyleSheet =
                    true

            } label: {

                Image(
                    systemName:
                        mapStyleIcon
                )
                .font(
                    .system(
                        size: 16,
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )
                .frame(
                    width: 46,
                    height: 43
                )
            }
            .buttonStyle(
                .plain
            )

            divider

            // MARK: Zoom In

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
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )
                .frame(
                    width: 46,
                    height: 43
                )
            }
            .buttonStyle(
                .plain
            )

            divider

            // MARK: Zoom Out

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
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )
                .frame(
                    width: 46,
                    height: 43
                )
            }
            .buttonStyle(
                .plain
            )
        }
        .background(
            .ultraThinMaterial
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
                CartographerTheme.divider,
                lineWidth: 0.8
            )
        }
        .shadow(
            color:
                .black.opacity(0.15),
            radius: 10,
            y: 4
        )
    }

    var divider: some View {

        Rectangle()
            .fill(
                CartographerTheme.divider
            )
            .frame(
                width: 30,
                height: 0.8
            )
    }

    func zoomIn() {

        let region =
            currentRegion ??
            defaultSearchRegion()

        let newRegion =
            MKCoordinateRegion(
                center:
                    region.center,
                span:
                    MKCoordinateSpan(
                        latitudeDelta:
                            max(
                                region
                                    .span
                                    .latitudeDelta
                                * 0.5,
                                0.0005
                            ),
                        longitudeDelta:
                            max(
                                region
                                    .span
                                    .longitudeDelta
                                * 0.5,
                                0.0005
                            )
                    )
            )

        currentRegion =
            newRegion

        withAnimation(
            .easeInOut(
                duration: 0.3
            )
        ) {

            cameraPosition =
                .region(
                    newRegion
                )
        }
    }

    func zoomOut() {

        let region =
            currentRegion ??
            defaultSearchRegion()

        let newRegion =
            MKCoordinateRegion(
                center:
                    region.center,
                span:
                    MKCoordinateSpan(
                        latitudeDelta:
                            min(
                                region
                                    .span
                                    .latitudeDelta
                                * 2,
                                120
                            ),
                        longitudeDelta:
                            min(
                                region
                                    .span
                                    .longitudeDelta
                                * 2,
                                120
                            )
                    )
            )

        currentRegion =
            newRegion

        withAnimation(
            .easeInOut(
                duration: 0.3
            )
        ) {

            cameraPosition =
                .region(
                    newRegion
                )
        }
    }
}

// MARK: - Map Style

private extension CreateRouteView {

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

// MARK: - Route Information

private extension CreateRouteView {

    var routeInformation: some View {

        VStack(
            spacing: 14
        ) {

            // MARK: Route Name

            VStack(
                alignment: .leading,
                spacing: 8
            ) {

                Text(
                    "ROUTE NAME"
                )
                .font(
                    .caption.weight(
                        .bold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )

                HStack(
                    spacing: 12
                ) {

                    Image(
                        systemName:
                            "point.topleft.down.curvedto.point.bottomright.up"
                    )
                    .foregroundStyle(
                        CartographerTheme.primary
                    )

                    TextField(
                        "e.g. Kedarnath Trail",
                        text:
                            $routeName
                    )
                    .textInputAutocapitalization(
                        .words
                    )
                    .autocorrectionDisabled()
                    .foregroundStyle(
                        CartographerTheme.textPrimary
                    )
                    .tint(
                        CartographerTheme.primary
                    )
                }
                .padding(
                    .horizontal,
                    16
                )
                .frame(
                    height: 52
                )
                .background(
                    CartographerTheme.cardBackground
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
                        CartographerTheme.divider,
                        lineWidth: 1
                    )
                }
            }

            // MARK: Statistics

            HStack(
                spacing: 10
            ) {

                routeStatCard(
                    icon:
                        "mappin.and.ellipse",
                    title:
                        "Points",
                    value:
                        "\(points.count)"
                )

                routeStatCard(
                    icon:
                        "arrow.triangle.swap",
                    title:
                        "Distance",
                    value:
                        routeDistanceText
                )

                routeStatCard(
                    icon:
                        "clock",
                    title:
                        "Time",
                    value:
                        estimatedTimeText
                )
            }

            // MARK: Controls

            HStack(
                spacing: 10
            ) {

                Button {

                    isAddingPoint.toggle()

                    if !isAddingPoint {

                        selectedSearchCoordinate =
                            nil
                    }

                } label: {

                    HStack(
                        spacing: 8
                    ) {

                        Image(
                            systemName:
                                isAddingPoint
                                ? "hand.tap.fill"
                                : "plus.circle.fill"
                        )

                        Text(
                            isAddingPoint
                            ? "Tap Map"
                            : "Add Point"
                        )
                    }
                    .font(
                        .subheadline.weight(
                            .semibold
                        )
                    )
                    .foregroundStyle(
                        isAddingPoint
                        ? .white
                        : CartographerTheme.primary
                    )
                    .frame(
                        maxWidth: .infinity
                    )
                    .frame(
                        height: 48
                    )
                    .background(
                        isAddingPoint
                        ? AnyShapeStyle(
                            CartographerTheme
                                .primaryGradient
                        )
                        : AnyShapeStyle(
                            CartographerTheme
                                .cardBackground
                        )
                    )
                    .clipShape(
                        RoundedRectangle(
                            cornerRadius: 15,
                            style: .continuous
                        )
                    )
                    .overlay {

                        RoundedRectangle(
                            cornerRadius: 15,
                            style: .continuous
                        )
                        .stroke(
                            CartographerTheme.divider,
                            lineWidth: 1
                        )
                    }
                }
                .buttonStyle(
                    .plain
                )

                // MARK: Undo

                Button {

                    guard
                        !points.isEmpty
                    else {
                        return
                    }

                    points.removeLast()

                } label: {

                    Image(
                        systemName:
                            "arrow.uturn.backward"
                    )
                    .font(
                        .system(
                            size: 17,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(
                        points.isEmpty
                        ? CartographerTheme.textSecondary
                        : CartographerTheme.primary
                    )
                    .frame(
                        width: 48,
                        height: 48
                    )
                    .background(
                        CartographerTheme.cardBackground
                    )
                    .clipShape(
                        RoundedRectangle(
                            cornerRadius: 15,
                            style: .continuous
                        )
                    )
                    .overlay {

                        RoundedRectangle(
                            cornerRadius: 15,
                            style: .continuous
                        )
                        .stroke(
                            CartographerTheme.divider,
                            lineWidth: 1
                        )
                    }
                }
                .buttonStyle(
                    .plain
                )
                .disabled(
                    points.isEmpty
                )

                // MARK: Clear

                Button {

                    guard
                        !points.isEmpty
                    else {
                        return
                    }

                    showingClearAlert =
                        true

                } label: {

                    Image(
                        systemName:
                            "trash"
                    )
                    .font(
                        .system(
                            size: 17,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(
                        points.isEmpty
                        ? CartographerTheme.textSecondary
                        : .red
                    )
                    .frame(
                        width: 48,
                        height: 48
                    )
                    .background(
                        CartographerTheme.cardBackground
                    )
                    .clipShape(
                        RoundedRectangle(
                            cornerRadius: 15,
                            style: .continuous
                        )
                    )
                    .overlay {

                        RoundedRectangle(
                            cornerRadius: 15,
                            style: .continuous
                        )
                        .stroke(
                            CartographerTheme.divider,
                            lineWidth: 1
                        )
                    }
                }
                .buttonStyle(
                    .plain
                )
                .disabled(
                    points.isEmpty
                )
            }
        }
        .padding(
            .horizontal,
            16
        )
        .padding(
            .top,
            14
        )
    }

    func routeStatCard(
        icon: String,
        title: String,
        value: String
    ) -> some View {

        VStack(
            spacing: 6
        ) {

            Image(
                systemName:
                    icon
            )
            .font(
                .system(
                    size: 16,
                    weight: .semibold
                )
            )
            .foregroundStyle(
                CartographerTheme.primary
            )

            Text(
                value
            )
            .font(
                .subheadline.weight(
                    .bold
                )
            )
            .foregroundStyle(
                CartographerTheme.textPrimary
            )

            Text(
                title
            )
            .font(
                .caption2
            )
            .foregroundStyle(
                CartographerTheme.textSecondary
            )
        }
        .frame(
            maxWidth: .infinity
        )
        .frame(
            height: 78
        )
        .background(
            CartographerTheme.cardBackground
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
                CartographerTheme.divider,
                lineWidth: 1
            )
        }
    }
}

// MARK: - Save

private extension CreateRouteView {

    var saveButton: some View {

        Button {

            saveRoute()

        } label: {

            HStack(
                spacing: 10
            ) {

                Image(
                    systemName:
                        "checkmark.circle.fill"
                )

                Text(
                    "Save Route"
                )
                .font(
                    .headline.weight(
                        .bold
                    )
                )
            }
            .foregroundStyle(
                .white
            )
            .frame(
                maxWidth: .infinity
            )
            .frame(
                height: 56
            )
            .background(
                canSave
                ? AnyShapeStyle(
                    CartographerTheme
                        .primaryGradient
                )
                : AnyShapeStyle(
                    Color.gray.opacity(
                        0.35
                    )
                )
            )
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 18,
                    style: .continuous
                )
            )
        }
        .buttonStyle(
            .plain
        )
        .disabled(
            !canSave
        )
        .padding(
            .horizontal,
            16
        )
        .padding(
            .vertical,
            12
        )
    }

    func saveRoute() {

        let cleanedName =
            routeName.trimmingCharacters(
                in:
                    .whitespacesAndNewlines
            )

        guard
            !cleanedName.isEmpty
        else {
            return
        }

        guard
            points.count >= 2
        else {
            return
        }

        // Create route

        let newRoute =
            RouteModel(
                name:
                    cleanedName,
                distance:
                    routeDistance,
                estimatedTime:
                    estimatedTime,
                map:
                    map
            )

        // Create route points

        for (
            index,
            coordinate
        ) in points.enumerated() {

            let routePoint =
                RoutePointModel(
                    latitude:
                        coordinate.latitude,
                    longitude:
                        coordinate.longitude,
                    order:
                        index,
                    route:
                        newRoute
                )

            newRoute.points.append(
                routePoint
            )
        }

        // Add route to map

        map.routes.append(
            newRoute
        )

        map.routeCount =
            map.routes.count

        // Insert

        modelContext.insert(
            newRoute
        )

        do {

            try modelContext.save()

            dismiss()

        } catch {

            print(
                "❌ Failed to save route: \(error.localizedDescription)"
            )
        }
    }
}

// MARK: - Setup

private extension CreateRouteView {

    func setupMap() {

        selectedMapStyle =
            MapStyleOption(
                rawValue:
                    defaultMapStyle
            ) ?? .standard

        let region =
            defaultSearchRegion()

        currentRegion =
            region

        cameraPosition =
            .region(
                region
            )
    }

    func defaultSearchRegion()
        -> MKCoordinateRegion {

        // If route already has points,
        // focus around the route.

        if !points.isEmpty {

            let coordinates =
                points

            return region(
                from:
                    coordinates
            )
        }

        // Default India region.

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

        guard
            !coordinates.isEmpty
        else {

            return defaultSearchRegion()
        }

        let minLatitude =
            coordinates
                .map(\.latitude)
                .min() ?? 0

        let maxLatitude =
            coordinates
                .map(\.latitude)
                .max() ?? 0

        let minLongitude =
            coordinates
                .map(\.longitude)
                .min() ?? 0

        let maxLongitude =
            coordinates
                .map(\.longitude)
                .max() ?? 0

        let center =
            CLLocationCoordinate2D(

                latitude:
                    (minLatitude +
                     maxLatitude) / 2,

                longitude:
                    (minLongitude +
                     maxLongitude) / 2
            )

        let latitudeDelta =
            max(
                (maxLatitude -
                 minLatitude) * 1.8,
                0.02
            )

        let longitudeDelta =
            max(
                (maxLongitude -
                 minLongitude) * 1.8,
                0.02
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
}

// MARK: - Preview

#Preview {

    NavigationStack {

        CreateRouteView(
            map:
                MapModel(
                    name:
                        "Kedarnath Trip"
                )
        )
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
