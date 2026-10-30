//
//  RouteNavigationView.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 28/09/26.
//

import SwiftUI
import MapKit
import CoreLocation
import Combine

struct RouteNavigationView: View {

    // MARK: - Input

    let route: RouteModel

    // MARK: - Environment

    @Environment(\.dismiss)
    private var dismiss

    @Environment(\.colorScheme)
    private var colorScheme

    // MARK: - Location

    @StateObject
    private var locationManager =
        RouteLocationManager()

    // MARK: - Map State

    @State
    private var cameraPosition:
        MapCameraPosition = .automatic

    @State
    private var isFollowingUser = true

    @State
    private var hasStartedNavigation = false

    @State
    private var showEndNavigationAlert = false

    // MARK: - Computed Properties

    private var sortedPoints:
        [RoutePointModel] {

        route.points.sorted {
            $0.order < $1.order
        }
    }

    private var coordinates:
        [CLLocationCoordinate2D] {

        sortedPoints.map {

            CLLocationCoordinate2D(
                latitude: $0.latitude,
                longitude: $0.longitude
            )
        }
    }

    private var userLocation:
        CLLocation? {

        locationManager.location
    }

    // MARK: - Nearest Point

    private var nearestPointIndex: Int? {

        guard
            let userLocation,
            !sortedPoints.isEmpty
        else {
            return nil
        }

        var closestIndex: Int?
        var closestDistance =
            CLLocationDistance.greatestFiniteMagnitude

        for index in
            sortedPoints.indices {

            let point =
                sortedPoints[index]

            let coordinate =
                CLLocationCoordinate2D(
                    latitude:
                        point.latitude,
                    longitude:
                        point.longitude
                )

            let location =
                CLLocation(
                    latitude:
                        coordinate.latitude,
                    longitude:
                        coordinate.longitude
                )

            let distance =
                userLocation.distance(
                    from: location
                )

            if distance <
                closestDistance {

                closestDistance =
                    distance

                closestIndex =
                    index
            }
        }

        return closestIndex
    }

    // MARK: - Next Point

    private var nextPointIndex: Int? {

        guard
            let nearestPointIndex,
            !sortedPoints.isEmpty
        else {
            return sortedPoints.isEmpty
                ? nil
                : 0
        }

        if nearestPointIndex <
            sortedPoints.count - 1 {

            return nearestPointIndex + 1
        }

        return nil
    }

    // MARK: - Distance to Next Point

    private var distanceToNextPoint:
        CLLocationDistance {

        guard
            let userLocation,
            let nextPointIndex
        else {
            return 0
        }

        let point =
            sortedPoints[nextPointIndex]

        let destination =
            CLLocation(
                latitude:
                    point.latitude,
                longitude:
                    point.longitude
            )

        return userLocation.distance(
            from: destination
        )
    }

    // MARK: - Remaining Route Distance

    private var remainingDistance:
        CLLocationDistance {

        guard
            let userLocation,
            !coordinates.isEmpty
        else {
            return route.distance
        }

        guard
            let nearestPointIndex
        else {
            return route.distance
        }

        var totalDistance: CLLocationDistance = 0

        // Distance from user to nearest route point.

        let nearestPoint =
            sortedPoints[nearestPointIndex]

        let nearestLocation =
            CLLocation(
                latitude:
                    nearestPoint.latitude,
                longitude:
                    nearestPoint.longitude
            )

        totalDistance +=
            userLocation.distance(
                from: nearestLocation
            )

        // Remaining route segments.

        if nearestPointIndex <
            sortedPoints.count - 1 {

            for index in nearestPointIndex..<(sortedPoints.count - 1) {
                
                let start =
                    sortedPoints[index]

                let end =
                    sortedPoints[index + 1]

                let startLocation =
                    CLLocation(
                        latitude:
                            start.latitude,
                        longitude:
                            start.longitude
                    )

                let endLocation =
                    CLLocation(
                        latitude:
                            end.latitude,
                        longitude:
                            end.longitude
                    )

                totalDistance +=
                    startLocation.distance(
                        from: endLocation
                    )
            }
        }

        return totalDistance
    }

    // MARK: - Progress

    private var progress: Double {

        guard
            route.distance > 0
        else {
            return 0
        }

        let remaining =
            remainingDistance

        let completed =
            route.distance - remaining

        return min(
            max(
                completed / route.distance,
                0
            ),
            1
        )
    }

    // MARK: - Remaining Time

    private var remainingTimeText: String {

        let distance =
            remainingDistance

        guard distance > 0 else {
            return "--"
        }

        // Average walking speed ≈ 1.4 m/s

        let seconds =
            distance / 1.4

        let minutes =
            Int(seconds / 60)

        if minutes < 1 {
            return "< 1 min"
        }

        if minutes < 60 {
            return "\(minutes) min"
        }

        let hours =
            minutes / 60

        let remainingMinutes =
            minutes % 60

        if remainingMinutes == 0 {
            return "\(hours) hr"
        }

        return
            "\(hours) hr \(remainingMinutes) min"
    }

    // MARK: - Distance Text

    private var remainingDistanceText: String {

        let distance =
            remainingDistance

        if distance < 1000 {

            return
                "\(Int(max(distance, 0))) m"
        }

        return String(
            format:
                "%.2f km",
            distance / 1000
        )
    }

    // MARK: - Next Point Text

    private var nextPointTitle: String {

        guard
            let nextPointIndex
        else {
            return "Route Complete"
        }

        if nextPointIndex ==
            sortedPoints.count - 1 {

            return "End Point"
        }

        return
            "Point \(nextPointIndex + 1)"
    }

    // MARK: - Body

    var body: some View {

        ZStack {

            CartographerTheme.background
                .ignoresSafeArea()

            map

            VStack {

                topBar

                Spacer()

                bottomPanel
            }
        }
        .onAppear {

            locationManager.startUpdating()

            focusRoute()
        }
        .onDisappear {

            locationManager.stopUpdating()
        }
        .onChange(
            of: locationManager.location
        ) { _, newLocation in

            guard
                hasStartedNavigation,
                isFollowingUser,
                let newLocation
            else {
                return
            }

            followUser(
                newLocation
            )
        }
        .alert(
            "End Navigation?",
            isPresented:
                $showEndNavigationAlert
        ) {

            Button(
                "Cancel",
                role: .cancel
            ) {}

            Button(
                "End Navigation",
                role: .destructive
            ) {

                hasStartedNavigation = false

                isFollowingUser = false

                focusRoute()
            }

        } message: {

            Text(
                "Your route will remain saved. You can start navigation again anytime."
            )
        }
    }
}

// MARK: - Map

private extension RouteNavigationView {

    var map: some View {

        Map(
            position:
                $cameraPosition
        ) {

            // User

            UserAnnotation()

            // Route

            if coordinates.count >= 2 {

                MapPolyline(
                    coordinates:
                        coordinates
                )
                .stroke(
                    CartographerTheme.primary,
                    lineWidth:
                        colorScheme == .dark
                        ? 7
                        : 6
                )
            }

            // Route Points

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
                    "\(index + 1)",
                    coordinate:
                        coordinate
                ) {

                    navigationMarker(
                        index:
                            index,
                        total:
                            sortedPoints.count
                    )
                }
            }
        }
        .mapStyle(
            colorScheme == .dark
            ? .standard(
                elevation:
                    .realistic,
                pointsOfInterest:
                    .excludingAll
            )
            : .standard(
                elevation:
                    .realistic
            )
        )
        .mapControls {

            MapCompass()

            MapScaleView()
        }
        .ignoresSafeArea()
    }

    // MARK: Navigation Marker

    func navigationMarker(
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

            return
                CartographerTheme.primary
        }()

        return ZStack {

            Circle()
                .fill(
                    markerColor
                )
                .frame(
                    width: 34,
                    height: 34
                )

            Circle()
                .stroke(
                    .white,
                    lineWidth: 3
                )
                .frame(
                    width: 34,
                    height: 34
                )

            if isStart {

                Image(
                    systemName:
                        "play.fill"
                )
                .font(
                    .system(
                        size: 10,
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
                        size: 11,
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
                        size: 12,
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
            radius: 5,
            y: 3
        )
    }
}

// MARK: - Top Bar

private extension RouteNavigationView {

    var topBar: some View {

        HStack(
            spacing: 12
        ) {

            Button {

                if hasStartedNavigation {

                    showEndNavigationAlert = true

                } else {

                    dismiss()
                }

            } label: {

                Image(
                    systemName:
                        "chevron.left"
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
                    width: 44,
                    height: 44
                )
                .background(
                    .ultraThinMaterial
                )
                .clipShape(
                    Circle()
                )
            }
            .buttonStyle(.plain)

            VStack(
                alignment: .leading,
                spacing: 2
            ) {

                Text(
                    hasStartedNavigation
                    ? "Navigation"
                    : "Route Preview"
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

                Text(
                    route.name
                )
                .font(
                    .system(
                        size: 12,
                        weight: .medium
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
                .lineLimit(1)
            }

            Spacer()

            Button {

                isFollowingUser.toggle()

                if isFollowingUser,
                   let location =
                    locationManager.location {

                    followUser(
                        location
                    )
                }

            } label: {

                Image(
                    systemName:
                        isFollowingUser
                        ? "location.fill"
                        : "location"
                )
                .font(
                    .system(
                        size: 16,
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    isFollowingUser
                    ? CartographerTheme.primary
                    : CartographerTheme.textPrimary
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
            }
            .buttonStyle(.plain)
        }
        .padding(
            .horizontal,
            16
        )
        .padding(
            .top,
            10
        )
    }
}

// MARK: - Bottom Panel

private extension RouteNavigationView {

    var bottomPanel: some View {

        VStack(
            alignment: .leading,
            spacing: 16
        ) {

            // Progress

            VStack(
                alignment: .leading,
                spacing: 7
            ) {

                HStack {

                    Text(
                        hasStartedNavigation
                        ? "Route Progress"
                        : "Route Overview"
                    )
                    .font(
                        .caption.weight(
                            .semibold
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                    )

                    Spacer()

                    Text(
                        "\(Int(progress * 100))%"
                    )
                    .font(
                        .caption.weight(
                            .bold
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.primary
                    )
                }

                GeometryReader { geometry in

                    ZStack(
                        alignment: .leading
                    ) {

                        Capsule()
                            .fill(
                                CartographerTheme.primary
                                    .opacity(0.12)
                            )

                        Capsule()
                            .fill(
                                CartographerTheme.primary
                            )
                            .frame(
                                width:
                                    geometry.size.width *
                                    progress
                            )
                    }
                }
                .frame(
                    height: 6
                )
            }

            // Main Information

            HStack(
                alignment: .center,
                spacing: 14
            ) {

                VStack(
                    alignment: .leading,
                    spacing: 4
                ) {

                    Text(
                        hasStartedNavigation
                        ? "Remaining"
                        : "Distance"
                    )
                    .font(
                        .caption
                    )
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                    )

                    Text(
                        hasStartedNavigation
                        ? remainingDistanceText
                        : routeDistanceText
                    )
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
                }

                Spacer()

                VStack(
                    alignment: .trailing,
                    spacing: 4
                ) {

                    Text(
                        hasStartedNavigation
                        ? "Walking Time"
                        : "Estimated Time"
                    )
                    .font(
                        .caption
                    )
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                    )

                    Text(
                        hasStartedNavigation
                        ? remainingTimeText
                        : routeTimeText
                    )
                    .font(
                        .system(
                            size: 18,
                            weight: .bold,
                            design: .rounded
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textPrimary
                    )
                }
            }

            // Next Point

            if hasStartedNavigation {

                nextPointCard
            }

            // Start / End

            Button {

                if hasStartedNavigation {

                    showEndNavigationAlert = true

                } else {

                    startNavigation()
                }

            } label: {

                HStack(
                    spacing: 10
                ) {

                    Image(
                        systemName:
                            hasStartedNavigation
                            ? "stop.fill"
                            : "location.fill"
                    )
                    .font(
                        .system(
                            size: 16,
                            weight: .bold
                        )
                    )

                    Text(
                        hasStartedNavigation
                        ? "End Navigation"
                        : "Start Navigation"
                    )
                    .font(
                        .system(
                            size: 16,
                            weight: .bold
                        )
                    )
                }
                .foregroundStyle(
                    hasStartedNavigation
                    ? .red
                    : .white
                )
                .frame(
                    maxWidth: .infinity
                )
                .frame(
                    height: 54
                )
                .background {

                    if hasStartedNavigation {

                        Color.red.opacity(
                            colorScheme == .dark
                            ? 0.15
                            : 0.08
                        )

                    } else {

                        CartographerTheme.primaryGradient
                    }
                }
                .clipShape(
                    RoundedRectangle(
                        cornerRadius: 18,
                        style: .continuous
                    )
                )
                .overlay {

                    if hasStartedNavigation {

                        RoundedRectangle(
                            cornerRadius: 18,
                            style: .continuous
                        )
                        .stroke(
                            Color.red.opacity(0.18),
                            lineWidth: 1
                        )
                    }
                }
            }
            .buttonStyle(.plain)
        }
        .padding(
            .horizontal,
            18
        )
        .padding(
            .top,
            18
        )
        .padding(
            .bottom,
            14
        )
        .background(
            .ultraThinMaterial
        )
        .clipShape(
            RoundedRectangle(
                cornerRadius: 28,
                style: .continuous
            )
        )
        .overlay {

            RoundedRectangle(
                cornerRadius: 28,
                style: .continuous
            )
            .stroke(
                CartographerTheme.divider,
                lineWidth: 1
            )
        }
        .shadow(
            color:
                .black.opacity(
                    colorScheme == .dark
                    ? 0.35
                    : 0.16
                ),
            radius: 20,
            y: -5
        )
        .padding(
            .horizontal,
            12
        )
        .padding(
            .bottom,
            8
        )
    }

    // MARK: Next Point Card

    var nextPointCard: some View {

        HStack(
            spacing: 12
        ) {

            ZStack {

                Circle()
                    .fill(
                        CartographerTheme.primary
                            .opacity(0.12)
                    )
                    .frame(
                        width: 42,
                        height: 42
                    )

                Image(
                    systemName:
                        "arrow.turn.down.right"
                )
                .font(
                    .system(
                        size: 16,
                        weight: .bold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.primary
                )
            }

            VStack(
                alignment: .leading,
                spacing: 3
            ) {

                Text(
                    nextPointTitle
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
                    distanceToNextPoint > 0
                    ? "\(formatDistance(distanceToNextPoint)) away"
                    : "You are at this point"
                )
                .font(
                    .caption
                )
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
            }

            Spacer()

            if nextPointIndex == nil {

                Image(
                    systemName:
                        "checkmark.circle.fill"
                )
                .font(
                    .system(
                        size: 24,
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    .green
                )
            }
        }
        .padding(
            .horizontal,
            13
        )
        .padding(
            .vertical,
            10
        )
        .background(
            CartographerTheme.primary
                .opacity(
                    colorScheme == .dark
                    ? 0.08
                    : 0.05
                )
        )
        .clipShape(
            RoundedRectangle(
                cornerRadius: 16,
                style: .continuous
            )
        )
    }
}

// MARK: - Route Text

private extension RouteNavigationView {

    var routeDistanceText: String {

        if route.distance < 1000 {

            return
                "\(Int(route.distance)) m"
        }

        return String(
            format:
                "%.2f km",
            route.distance / 1000
        )
    }

    var routeTimeText: String {

        guard route.estimatedTime > 0 else {
            return "--"
        }

        let minutes =
            Int(
                route.estimatedTime / 60
            )

        if minutes < 60 {

            return "\(minutes) min"
        }

        let hours =
            minutes / 60

        let remaining =
            minutes % 60

        if remaining == 0 {

            return "\(hours) hr"
        }

        return
            "\(hours) hr \(remaining) min"
    }

    func formatDistance(
        _ distance: CLLocationDistance
    ) -> String {

        if distance < 1000 {

            return
                "\(Int(distance)) m"
        }

        return String(
            format:
                "%.1f km",
            distance / 1000
        )
    }
}

// MARK: - Navigation Actions

private extension RouteNavigationView {

    func startNavigation() {

        hasStartedNavigation = true

        isFollowingUser = true

        locationManager.startUpdating()

        if let location =
            locationManager.location {

            followUser(
                location
            )

        } else {

            focusRoute()
        }
    }

    func followUser(
        _ location: CLLocation
    ) {

        guard
            hasStartedNavigation
        else {
            return
        }

        let coordinate =
            location.coordinate

        cameraPosition =
            .camera(
                MapCamera(
                    centerCoordinate:
                        coordinate,
                    distance:
                        850,
                    heading:
                        location.course >= 0
                        ? location.course
                        : 0,
                    pitch:
                        45
                )
            )
    }

    func focusRoute() {

        guard
            !coordinates.isEmpty
        else {
            return
        }

        let latitudes =
            coordinates.map(
                \.latitude
            )

        let longitudes =
            coordinates.map(
                \.longitude
            )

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
            return
        }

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
                 minLatitude) * 1.7,
                0.01
            )

        let longitudeDelta =
            max(
                (maxLongitude -
                 minLongitude) * 1.7,
                0.01
            )

        cameraPosition =
            .region(
                MKCoordinateRegion(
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
            )
    }
}

// MARK: - Preview

#Preview("Route Navigation") {

    RouteNavigationPreview()
}

private struct RouteNavigationPreview:
    View {

    private let route: RouteModel

    init() {

        let map =
            MapModel(
                name:
                    "Kedarnath Trip"
            )

        let newRoute =
            RouteModel(
                name:
                    "Kedarnath Temple Trail",
                distance:
                    1870,
                estimatedTime:
                    1335,
                map:
                    map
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
                    newRoute
            )

        let point2 =
            RoutePointModel(
                latitude:
                    30.7365,
                longitude:
                    79.0675,
                order:
                    1,
                route:
                    newRoute
            )

        let point3 =
            RoutePointModel(
                latitude:
                    30.7375,
                longitude:
                    79.0690,
                order:
                    2,
                route:
                    newRoute
            )

        newRoute.points = [
            point1,
            point2,
            point3
        ]

        self.route =
            newRoute
    }

    var body: some View {

        NavigationStack {

            RouteNavigationView(
                route:
                    route
            )
        }
    }
}
