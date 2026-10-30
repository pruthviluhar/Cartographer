//
//  RouteDetailView.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 04/09/26.
//

import SwiftUI
import SwiftData
import MapKit

struct RouteDetailView: View {

    // MARK: - Input

    let route: RouteModel

    // MARK: - Environment

    @Environment(\.dismiss)
    private var dismiss

    @Environment(\.modelContext)
    private var modelContext

    @Environment(\.colorScheme)
    private var colorScheme

    // MARK: - State

    @State private var position: MapCameraPosition = .automatic
    @State private var showDeleteAlert = false
    @State private var showMap = false
    @State private var showEditRoute = false

    // MARK: - Computed Properties

    private var sortedPoints: [RoutePointModel] {

        route.points.sorted {
            $0.order < $1.order
        }
    }

    private var coordinates: [CLLocationCoordinate2D] {

        sortedPoints.map {

            CLLocationCoordinate2D(
                latitude: $0.latitude,
                longitude: $0.longitude
            )
        }
    }

    private var distanceText: String {

        if route.distance < 1000 {

            return "\(Int(route.distance)) m"
        }

        return String(
            format: "%.2f km",
            route.distance / 1000
        )
    }

    private var timeText: String {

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

        let remainingMinutes =
            minutes % 60

        if remainingMinutes == 0 {

            return "\(hours) hr"
        }

        return "\(hours) hr \(remainingMinutes) min"
    }

    // MARK: - Body

    var body: some View {

        ScrollView(
            showsIndicators: false
        ) {

            VStack(
                alignment: .leading,
                spacing: 20
            ) {

                routeHeader

                routeMap

                // MARK: Navigation

                navigationButton

                // MARK: Open Map

                openMapButton

                statistics

                pointsSection

                deleteButton
            }
            .padding(
                .top,
                8
            )
            .padding(
                .bottom,
                30
            )
        }
        .background(
            CartographerTheme.background
                .ignoresSafeArea()
        )
        .navigationTitle(
            "Route Details"
        )
        .navigationBarTitleDisplayMode(
            .inline
        )
        .toolbar {

            ToolbarItem(
                placement: .topBarTrailing
            ) {

                Button {

                    showEditRoute = true

                } label: {

                    Image(
                        systemName: "pencil"
                    )
                    .font(
                        .system(
                            size: 15,
                            weight: .semibold
                        )
                    )
                }
            }
        }

        // MARK: Edit Sheet

        .sheet(
            isPresented:
                $showEditRoute
        ) {

            EditRouteView(
                route: route
            )
        }

        // MARK: Map Sheet

        .sheet(
            isPresented:
                $showMap
        ) {

            if let map = route.map {

                NavigationStack {

                    MapView(
                        map: map,
                        focusedRoute: route
                    )
                }
            }
        }

        // MARK: Delete Alert

        .alert(
            "Delete Route?",
            isPresented:
                $showDeleteAlert
        ) {

            Button(
                "Cancel",
                role: .cancel
            ) {}

            Button(
                "Delete",
                role: .destructive
            ) {

                deleteRoute()
            }

        } message: {

            Text(
                "This route and all of its points will be permanently deleted."
            )
        }
    }
}


// MARK: - Header

private extension RouteDetailView {

    var routeHeader: some View {

        VStack(
            alignment: .leading,
            spacing: 12
        ) {

            HStack(
                spacing: 14
            ) {

                ZStack {

                    RoundedRectangle(
                        cornerRadius: 18,
                        style: .continuous
                    )
                    .fill(
                        CartographerTheme.primary
                            .opacity(
                                colorScheme == .dark
                                ? 0.18
                                : 0.10
                            )
                    )
                    .frame(
                        width: 58,
                        height: 58
                    )

                    Image(
                        systemName:
                            "point.topleft.down.to.point.bottomright.curvepath"
                    )
                    .font(
                        .system(
                            size: 22,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.primary
                    )
                }

                VStack(
                    alignment: .leading,
                    spacing: 4
                ) {

                    Text(
                        route.name
                    )
                    .font(
                        .system(
                            size: 23,
                            weight: .bold,
                            design: .rounded
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textPrimary
                    )
                    .lineLimit(2)

                    if let map = route.map {

                        HStack(
                            spacing: 5
                        ) {

                            Image(
                                systemName:
                                    "map.fill"
                            )
                            .font(
                                .system(
                                    size: 10,
                                    weight: .semibold
                                )
                            )

                            Text(
                                map.name
                            )
                            .font(
                                .subheadline
                            )
                        }
                        .foregroundStyle(
                            CartographerTheme.textSecondary
                        )
                    }
                }

                Spacer()
            }
        }
        .padding(
            .horizontal,
            20
        )
    }
}


// MARK: - Route Map

private extension RouteDetailView {

    var routeMap: some View {

        ZStack(
            alignment: .topTrailing
        ) {

            Map(
                position: $position
            ) {

                UserAnnotation()

                // MARK: Route Line

                if coordinates.count >= 2 {

                    MapPolyline(
                        coordinates:
                            coordinates
                    )
                    .stroke(
                        CartographerTheme.primary,
                        lineWidth:
                            colorScheme == .dark
                            ? 6
                            : 5
                    )
                }

                // MARK: Route Points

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

                        routePointMarker(
                            index: index,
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

                MapUserLocationButton()
            }
            .frame(
                height: 360
            )
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 26,
                    style: .continuous
                )
            )
            .overlay {

                RoundedRectangle(
                    cornerRadius: 26,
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
                        : 0.12
                    ),
                radius: 18,
                y: 7
            )
            .padding(
                .horizontal,
                16
            )
            .onAppear {

                focusRoute()
            }

            // MARK: Map Badge

            mapBadge
                .padding(
                    .top,
                    14
                )
                .padding(
                    .trailing,
                    28
                )
        }
    }

    // MARK: Map Badge

    var mapBadge: some View {

        HStack(
            spacing: 7
        ) {

            Image(
                systemName:
                    "point.topleft.down.to.point.bottomright.curvepath"
            )
            .font(
                .system(
                    size: 12,
                    weight: .bold
                )
            )

            Text(
                "\(sortedPoints.count) points"
            )
            .font(
                .caption.weight(
                    .semibold
                )
            )
        }
        .foregroundStyle(
            CartographerTheme.textPrimary
        )
        .padding(
            .horizontal,
            12
        )
        .frame(
            height: 34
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

    // MARK: Focus Route

    func focusRoute() {

        guard !coordinates.isEmpty else {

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

        position =
            .region(
                MKCoordinateRegion(
                    center: center,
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


// MARK: - Route Point Marker

private extension RouteDetailView {

    func routePointMarker(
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

            Circle()
                .fill(
                    markerColor
                )
                .frame(
                    width: 34,
                    height: 34
                )

            Circle()
                .fill(
                    markerColor
                )
                .blur(
                    radius: 7
                )
                .opacity(
                    colorScheme == .dark
                    ? 0.55
                    : 0.25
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
                .black.opacity(0.28),
            radius: 5,
            y: 3
        )
    }
}


// MARK: - Navigation

private extension RouteDetailView {

    var navigationButton: some View {

        Button {

            startNavigation()

        } label: {

            HStack(
                spacing: 12
            ) {

                ZStack {

                    Circle()
                        .fill(
                            .white.opacity(
                                0.16
                            )
                        )
                        .frame(
                            width: 36,
                            height: 36
                        )

                    Image(
                        systemName:
                            "figure.walk"
                    )
                    .font(
                        .system(
                            size: 16,
                            weight: .semibold
                        )
                    )
                }

                VStack(
                    alignment: .leading,
                    spacing: 2
                ) {

                    Text(
                        "Start Navigation"
                    )
                    .font(
                        .headline.weight(
                            .semibold
                        )
                    )

                    Text(
                        "Get walking directions to the destination"
                    )
                    .font(
                        .caption
                    )
                    .opacity(0.82)
                    .lineLimit(1)
                }

                Spacer()

                Image(
                    systemName:
                        "arrow.triangle.turn.up.right.diamond.fill"
                )
                .font(
                    .system(
                        size: 16,
                        weight: .bold
                    )
                )
            }
            .foregroundStyle(
                .white
            )
            .padding(
                .horizontal,
                16
            )
            .frame(
                height: 68
            )
            .background(
                CartographerTheme.primaryGradient
            )
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 20,
                    style: .continuous
                )
            )
            .shadow(
                color:
                    CartographerTheme.primary
                        .opacity(0.28),
                radius: 12,
                y: 6
            )
        }
        .buttonStyle(.plain)
        .disabled(
            sortedPoints.count < 2
        )
        .opacity(
            sortedPoints.count >= 2
            ? 1
            : 0.45
        )
        .padding(
            .horizontal,
            16
        )
    }

    // MARK: Start Navigation

    func startNavigation() {

        guard
            let startPoint =
                sortedPoints.first,
            let endPoint =
                sortedPoints.last,
            sortedPoints.count >= 2
        else {

            return
        }

        let startCoordinate =
            CLLocationCoordinate2D(
                latitude:
                    startPoint.latitude,
                longitude:
                    startPoint.longitude
            )

        let endCoordinate =
            CLLocationCoordinate2D(
                latitude:
                    endPoint.latitude,
                longitude:
                    endPoint.longitude
            )

        let startItem =
            MKMapItem(
                location:
                    CLLocation(
                        latitude:
                            startCoordinate.latitude,
                        longitude:
                            startCoordinate.longitude
                    ),
                address: nil
            )

        let endItem =
            MKMapItem(
                location:
                    CLLocation(
                        latitude:
                            endCoordinate.latitude,
                        longitude:
                            endCoordinate.longitude
                    ),
                address: nil
            )

        endItem.name =
            route.name

        startItem.name =
            "Start"

        let launchOptions:
            [String: Any] = [

                MKLaunchOptionsDirectionsModeKey:
                    MKLaunchOptionsDirectionsModeWalking
            ]

        MKMapItem.openMaps(
            with: [
                startItem,
                endItem
            ],
            launchOptions:
                launchOptions
        )
    }
}


// MARK: - Open Map

private extension RouteDetailView {

    var openMapButton: some View {

        Button {

            showMap = true

        } label: {

            HStack(
                spacing: 12
            ) {

                ZStack {

                    Circle()
                        .fill(
                            .white.opacity(
                                0.16
                            )
                        )
                        .frame(
                            width: 34,
                            height: 34
                        )

                    Image(
                        systemName:
                            "map.fill"
                    )
                    .font(
                        .system(
                            size: 15,
                            weight: .semibold
                        )
                    )
                }

                VStack(
                    alignment: .leading,
                    spacing: 2
                ) {

                    Text(
                        "Open in Map"
                    )
                    .font(
                        .headline.weight(
                            .semibold
                        )
                    )

                    Text(
                        "View and edit this route"
                    )
                    .font(
                        .caption
                    )
                    .opacity(0.82)
                }

                Spacer()

                Image(
                    systemName:
                        "arrow.up.right"
                )
                .font(
                    .system(
                        size: 14,
                        weight: .bold
                    )
                )
            }
            .foregroundStyle(
                .white
            )
            .padding(
                .horizontal,
                16
            )
            .frame(
                height: 64
            )
            .background(
                CartographerTheme.primaryGradient
            )
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 19,
                    style: .continuous
                )
            )
            .shadow(
                color:
                    CartographerTheme.primary
                        .opacity(0.25),
                radius: 12,
                y: 6
            )
        }
        .buttonStyle(.plain)
        .padding(
            .horizontal,
            16
        )
    }
}


// MARK: - Statistics

private extension RouteDetailView {

    var statistics: some View {

        VStack(
            alignment: .leading,
            spacing: 12
        ) {

            sectionTitle(
                "ROUTE INFORMATION"
            )

            HStack(
                spacing: 10
            ) {

                statCard(
                    icon:
                        "arrow.left.and.right",
                    title:
                        "Distance",
                    value:
                        distanceText
                )

                statCard(
                    icon:
                        "clock",
                    title:
                        "Walking Time",
                    value:
                        timeText
                )

                statCard(
                    icon:
                        "mappin",
                    title:
                        "Points",
                    value:
                        "\(sortedPoints.count)"
                )
            }
        }
        .padding(
            .horizontal,
            16
        )
    }

    func statCard(
        icon: String,
        title: String,
        value: String
    ) -> some View {

        VStack(
            spacing: 7
        ) {

            Image(
                systemName: icon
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
                .system(
                    size: 14,
                    weight: .bold
                )
            )
            .foregroundStyle(
                CartographerTheme.textPrimary
            )
            .lineLimit(1)
            .minimumScaleFactor(
                0.75
            )

            Text(
                title
            )
            .font(
                .caption2.weight(
                    .medium
                )
            )
            .foregroundStyle(
                CartographerTheme.textSecondary
            )
            .lineLimit(1)
        }
        .frame(
            maxWidth: .infinity
        )
        .frame(
            height: 92
        )
        .background(
            .ultraThinMaterial
        )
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

    func sectionTitle(
        _ title: String
    ) -> some View {

        Text(
            title
        )
        .font(
            .caption.weight(
                .bold
            )
        )
        .tracking(0.5)
        .foregroundStyle(
            CartographerTheme.textSecondary
        )
    }
}


// MARK: - Points

private extension RouteDetailView {

    var pointsSection: some View {

        VStack(
            alignment: .leading,
            spacing: 12
        ) {

            sectionTitle(
                "ROUTE POINTS"
            )

            VStack(
                spacing: 0
            ) {

                if sortedPoints.isEmpty {

                    emptyPointsView

                } else {

                    ForEach(
                        Array(
                            sortedPoints.enumerated()
                        ),
                        id: \.element.id
                    ) { index, point in

                        pointRow(
                            index: index,
                            point: point
                        )

                        if index <
                            sortedPoints.count - 1 {

                            Divider()
                                .foregroundStyle(
                                    CartographerTheme.divider
                                )
                                .padding(
                                    .leading,
                                    70
                                )
                        }
                    }
                }
            }
            .background(
                .ultraThinMaterial
            )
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
        .padding(
            .horizontal,
            16
        )
    }

    // MARK: Empty Points

    var emptyPointsView: some View {

        VStack(
            spacing: 10
        ) {

            Image(
                systemName:
                    "mappin.slash"
            )
            .font(
                .system(
                    size: 24,
                    weight: .medium
                )
            )
            .foregroundStyle(
                CartographerTheme.textSecondary
            )

            Text(
                "No route points"
            )
            .font(
                .subheadline.weight(
                    .semibold
                )
            )
            .foregroundStyle(
                CartographerTheme.textPrimary
            )
        }
        .frame(
            maxWidth: .infinity
        )
        .padding(
            .vertical,
            28
        )
    }

    // MARK: Point Row

    func pointRow(
        index: Int,
        point: RoutePointModel
    ) -> some View {

        let isStart =
            index == 0

        let isEnd =
            index ==
            sortedPoints.count - 1

        return HStack(
            spacing: 14
        ) {

            ZStack {

                Circle()
                    .fill(

                        isStart
                        ? Color.green.opacity(
                            0.14
                        )

                        : isEnd
                        ? Color.red.opacity(
                            0.14
                        )

                        : CartographerTheme
                            .primary
                            .opacity(
                                0.12
                            )
                    )
                    .frame(
                        width: 44,
                        height: 44
                    )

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
                        .green
                    )

                } else if isEnd {

                    Image(
                        systemName:
                            "flag.fill"
                    )
                    .font(
                        .system(
                            size: 12,
                            weight: .bold
                        )
                    )
                    .foregroundStyle(
                        .red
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
                        CartographerTheme.primary
                    )
                }
            }

            VStack(
                alignment: .leading,
                spacing: 4
            ) {

                Text(

                    isStart
                    ? "Start Point"

                    : isEnd
                    ? "End Point"

                    : "Point \(index + 1)"
                )
                .font(
                    .subheadline.weight(
                        .semibold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )

                Text(
                    String(
                        format:
                            "%.5f, %.5f",
                        point.latitude,
                        point.longitude
                    )
                )
                .font(
                    .caption
                )
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
                .monospacedDigit()
            }

            Spacer()
        }
        .padding(
            .horizontal,
            16
        )
        .padding(
            .vertical,
            13
        )
    }
}


// MARK: - Delete

private extension RouteDetailView {

    var deleteButton: some View {

        Button {

            showDeleteAlert = true

        } label: {

            HStack(
                spacing: 9
            ) {

                Image(
                    systemName:
                        "trash"
                )

                Text(
                    "Delete Route"
                )
                .font(
                    .headline.weight(
                        .semibold
                    )
                )
            }
            .foregroundStyle(
                .red
            )
            .frame(
                maxWidth: .infinity
            )
            .frame(
                height: 54
            )
            .background(
                Color.red.opacity(
                    colorScheme == .dark
                    ? 0.13
                    : 0.07
                )
            )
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
                    Color.red.opacity(
                        0.16
                    ),
                    lineWidth: 1
                )
            }
        }
        .buttonStyle(.plain)
        .padding(
            .horizontal,
            16
        )
    }

    @MainActor
    func deleteRoute() {

        if let map = route.map {

            map.routeCount =
                max(
                    0,
                    map.routeCount - 1
                )
        }

        modelContext.delete(
            route
        )

        do {

            try modelContext.save()

            dismiss()

        } catch {

            print(
                "❌ Failed to delete route: \(error.localizedDescription)"
            )
        }
    }
}


// MARK: - Preview

#Preview(
    "Route Details"
) {

    RouteDetailPreview()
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

private struct RouteDetailPreview:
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

            RouteDetailView(
                route:
                    route
            )
        }
    }
}
