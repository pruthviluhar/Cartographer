//
//  EditRouteView.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 05/09/26.
//

import SwiftUI
import SwiftData
import MapKit

struct EditRouteView: View {
    private var preferences = MapPreferences()

    // MARK: - Input

    let route: RouteModel

    // MARK: - Environment

    @Environment(\.dismiss)
    private var dismiss

    @Environment(\.modelContext)
    private var modelContext

    // MARK: - State

    @State private var routeName: String
    @State private var points: [DraftRoutePoint]

    @State private var cameraPosition: MapCameraPosition = .automatic
    @State private var isAddingPoint = false
    @State private var showClearAlert = false

    // MARK: - Init

    init(route: RouteModel) {

        self.route = route

        _routeName = State(
            initialValue: route.name
        )

        let existingPoints = route.points
            .sorted {
                $0.order < $1.order
            }
            .map {

                DraftRoutePoint(
                    id: $0.id,
                    latitude: $0.latitude,
                    longitude: $0.longitude
                )
            }

        _points = State(
            initialValue: existingPoints
        )
    }

    // MARK: - Computed Properties

    private var coordinates:
        [CLLocationCoordinate2D] {

        points.map {

            CLLocationCoordinate2D(
                latitude: $0.latitude,
                longitude: $0.longitude
            )
        }
    }

    private var distance: Double {

        guard coordinates.count >= 2 else {
            return 0
        }

        var total: Double = 0

        for index in 0..<(coordinates.count - 1) {

            let start = CLLocation(
                latitude:
                    coordinates[index].latitude,
                longitude:
                    coordinates[index].longitude
            )

            let end = CLLocation(
                latitude:
                    coordinates[index + 1].latitude,
                longitude:
                    coordinates[index + 1].longitude
            )

            total += start.distance(
                from: end
            )
        }

        return total
    }

    private var estimatedTime: Double {

        guard distance > 0 else {
            return 0
        }

        // Average walking speed ≈ 1.4 m/s
        return distance / 1.4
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

    @State private var saveFailed = false
    var body: some View {

        NavigationStack {

            ZStack {

                CartographerTheme.background
                    .ignoresSafeArea()

                ScrollView(
                    showsIndicators: false
                ) {

                    VStack(
                        alignment: .leading,
                        spacing: 22
                    ) {

                        nameSection

                        mapSection

                        mapInstruction

                        routeInformation

                        pointsSection

                        saveButton
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Edit Route")
            .navigationBarTitleDisplayMode(.inline)
            .alert("Unable to save the route.", isPresented: $saveFailed) {}
            .toolbar {

                ToolbarItem(
                    placement: .topBarLeading
                ) {

                    Button("Cancel") {

                        dismiss()
                    }
                }

                ToolbarItem(
                    placement: .topBarTrailing
                ) {

                    Button {

                        showClearAlert = true

                    } label: {

                        Image(
                            systemName: "trash"
                        )
                        .foregroundStyle(.red)
                    }
                    .disabled(
                        points.isEmpty
                    )
                }
            }
            .alert(
                "Remove All Points?",
                isPresented: $showClearAlert
            ) {

                Button(
                    "Remove All",
                    role: .destructive
                ) {

                    points.removeAll()
                    isAddingPoint = false
                }

                Button(
                    "Cancel",
                    role: .cancel
                ) {}

            } message: {

                Text(
                    "All route points will be removed. You can add new points on the map."
                )
            }
        }
    }
}


// MARK: - Name

private extension EditRouteView {

    var nameSection: some View {

        VStack(
            alignment: .leading,
            spacing: 10
        ) {

            sectionHeader(
                title: "Route Name",
                icon:
                    "point.topleft.down.to.point.bottomright.curvepath"
            )

            TextField(
                "Enter route name",
                text: $routeName
            )
            .textInputAutocapitalization(.words)
            .font(
                .system(
                    size: 16,
                    weight: .medium
                )
            )
            .padding(.horizontal, 16)
            .frame(height: 54)
            .background(
                Rectangle()
                    .fill(.ultraThinMaterial)
            )
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 17,
                    style: .continuous
                )
            )
        }
    }
}


// MARK: - Map

private extension EditRouteView {

    var mapSection: some View {

        MapReader { proxy in

            Map(
                position: $cameraPosition
            ) {

                if preferences.showUser { UserAnnotation() }

                if coordinates.count >= 2 {

                    MapPolyline(
                        coordinates: coordinates
                    )
                    .stroke(
                        CartographerTheme.primary,
                        lineWidth: 5
                    )
                }

                ForEach(
                    Array(
                        points.enumerated()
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
                        coordinate: coordinate
                    ) {

                        pointMarker(
                            index: index,
                            total: points.count
                        )
                    }
                }
            }
            .mapStyle(preferences.mapStyle)
            .mapControls {

                if preferences.compass { MapCompass() }

                MapScaleView()

                if preferences.showUser { MapUserLocationButton() }
            }
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 24,
                    style: .continuous
                )
            )
            .frame(height: 350)
            .overlay(
                alignment: .topTrailing
            ) {

                addPointButton
            }
            .simultaneousGesture(

                SpatialTapGesture()
                    .onEnded { value in

                        guard isAddingPoint else {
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

                        let newPoint =
                            DraftRoutePoint(
                                latitude:
                                    coordinate.latitude,
                                longitude:
                                    coordinate.longitude
                            )

                        points.append(
                            newPoint
                        )
                    }
            )
            .onAppear {

                focusMap()
            }
        }
    }

    var addPointButton: some View {

        Button {

            isAddingPoint.toggle()

        } label: {

            HStack(spacing: 7) {

                Image(
                    systemName:
                        isAddingPoint
                        ? "xmark"
                        : "plus"
                )

                Text(
                    isAddingPoint
                    ? "Done"
                    : "Add Point"
                )
                .font(
                    .system(
                        size: 13,
                        weight: .semibold
                    )
                )
            }
            .foregroundStyle(
                isAddingPoint
                ? .white
                : CartographerTheme.textPrimary
            )
            .padding(
                .horizontal,
                13
            )
            .frame(height: 40)
            .background {

                if isAddingPoint {

                    CartographerTheme.primary

                } else {

                    Rectangle()
                        .fill(
                            .ultraThinMaterial
                        )
                }
            }
            .clipShape(
                Capsule()
            )
        }
        .buttonStyle(.plain)
        .padding(12)
    }

    func pointMarker(
        index: Int,
        total: Int
    ) -> some View {

        let isStart =
            index == 0

        let isEnd =
            index == total - 1

        return ZStack {

            Circle()
                .fill(
                    isStart
                    ? Color.green
                    : isEnd
                    ? Color.red
                    : CartographerTheme.primary
                )
                .frame(
                    width: 32,
                    height: 32
                )

            Circle()
                .stroke(
                    .white,
                    lineWidth: 3
                )
                .frame(
                    width: 32,
                    height: 32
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
                .foregroundStyle(.white)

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
                .foregroundStyle(.white)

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
                .foregroundStyle(.white)
            }
        }
        .shadow(
            color:
                .black.opacity(0.20),
            radius: 4,
            y: 2
        )
    }

    func focusMap() {

        guard !points.isEmpty else {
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

        guard coordinates.count > 1 else {

            if let first =
                coordinates.first {

                cameraPosition =
                    .region(
                        MKCoordinateRegion(
                            center: first,
                            span:
                                MKCoordinateSpan(
                                    latitudeDelta:
                                        0.01,
                                    longitudeDelta:
                                        0.01
                                )
                        )
                    )
            }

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

        guard let minLatitude =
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

        let latitudeSpan =
            max(
                (maxLatitude -
                 minLatitude) * 1.6,
                0.01
            )

        let longitudeSpan =
            max(
                (maxLongitude -
                 minLongitude) * 1.6,
                0.01
            )

        cameraPosition =
            .region(
                MKCoordinateRegion(
                    center: center,
                    span:
                        MKCoordinateSpan(
                            latitudeDelta:
                                latitudeSpan,
                            longitudeDelta:
                                longitudeSpan
                        )
                )
            )
    }
}


// MARK: - Map Instruction

private extension EditRouteView {

    var mapInstruction: some View {

        HStack(spacing: 10) {

            Image(
                systemName:
                    isAddingPoint
                    ? "hand.tap.fill"
                    : "info.circle.fill"
            )
            .foregroundStyle(
                CartographerTheme.primary
            )

            Text(
                isAddingPoint
                ? "Tap anywhere on the map to add a route point."
                : "Tap “Add Point” when you want to add another point."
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

            Spacer()
        }
        .padding(14)
        .background(
            CartographerTheme.primary
                .opacity(0.08)
        )
        .clipShape(
            RoundedRectangle(
                cornerRadius: 15,
                style: .continuous
            )
        )
    }
}


// MARK: - Route Information

private extension EditRouteView {

    var routeInformation: some View {

        VStack(
            alignment: .leading,
            spacing: 12
        ) {

            sectionHeader(
                title: "Route Information",
                icon: "chart.bar.fill"
            )

            HStack(spacing: 10) {

                infoCard(
                    icon:
                        "arrow.left.and.right",
                    title: "Direct",
                    value: distanceText
                )

                infoCard(
                    icon: "clock",
                    title: "Est. walk",
                    value: timeText
                )

                infoCard(
                    icon: "mappin",
                    title: "Points",
                    value:
                        "\(points.count)"
                )
            }
        }
    }

    var distanceText: String {

        if distance < 1000 {

            return "\(Int(distance)) m"

        } else {

            return String(
                format:
                    "%.2f km",
                distance / 1000
            )
        }
    }

    var timeText: String {

        guard estimatedTime > 0 else {
            return "--"
        }

        let minutes =
            Int(
                estimatedTime / 60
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

        return "\(hours) hr \(remaining) min"
    }

    func infoCard(
        icon: String,
        title: String,
        value: String
    ) -> some View {

        VStack(spacing: 6) {

            Image(
                systemName: icon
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

            Text(value)
                .font(
                    .system(
                        size: 13,
                        weight: .bold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(title)
                .font(.caption2)
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
        }
        .frame(
            maxWidth: .infinity
        )
        .frame(height: 82)
        .background(
            Rectangle()
                .fill(.ultraThinMaterial)
        )
        .clipShape(
            RoundedRectangle(
                cornerRadius: 16,
                style: .continuous
            )
        )
    }
}


// MARK: - Points

private extension EditRouteView {

    var pointsSection: some View {

        VStack(
            alignment: .leading,
            spacing: 12
        ) {

            HStack {

                sectionHeader(
                    title: "Route Points",
                    icon: "mappin.and.ellipse"
                )

                Spacer()

                Text(
                    "\(points.count)"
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
                .frame(height: 28)
                .background(
                    CartographerTheme.primary
                        .opacity(0.10)
                )
                .clipShape(
                    Capsule()
                )
            }

            if points.isEmpty {

                emptyPointsView

            } else {

                VStack(spacing: 0) {

                    ForEach(
                        Array(
                            points.enumerated()
                        ),
                        id: \.element.id
                    ) { index, point in

                        pointRow(
                            index: index,
                            point: point
                        )

                        if index <
                            points.count - 1 {

                            Divider()
                                .padding(
                                    .leading,
                                    58
                                )
                        }
                    }
                }
                .background(
                    Rectangle()
                        .fill(
                            .ultraThinMaterial
                        )
                )
                .clipShape(
                    RoundedRectangle(
                        cornerRadius: 20,
                        style: .continuous
                    )
                )
            }
        }
    }

    var emptyPointsView: some View {

        VStack(spacing: 10) {

            Image(
                systemName:
                    "mappin.slash"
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

            Text(
                "No Route Points"
            )
            .font(
                .headline.weight(
                    .semibold
                )
            )

            Text(
                "Tap Add Point and then tap the map to create your route."
            )
            .font(.caption)
            .multilineTextAlignment(
                .center
            )
            .foregroundStyle(
                CartographerTheme.textSecondary
            )
        }
        .frame(
            maxWidth: .infinity
        )
        .padding(25)
        .background(
            Rectangle()
                .fill(
                    .ultraThinMaterial
                )
        )
        .clipShape(
            RoundedRectangle(
                cornerRadius: 20,
                style: .continuous
            )
        )
    }

    func pointRow(
        index: Int,
        point: DraftRoutePoint
    ) -> some View {

        HStack(spacing: 13) {

            ZStack {

                Circle()
                    .fill(
                        index == 0
                        ? Color.green.opacity(0.12)
                        : index ==
                            points.count - 1
                        ? Color.red.opacity(0.12)
                        : CartographerTheme.primary
                            .opacity(0.10)
                    )
                    .frame(
                        width: 40,
                        height: 40
                    )

                if index == 0 {

                    Image(
                        systemName:
                            "play.fill"
                    )
                    .font(
                        .system(
                            size: 11,
                            weight: .bold
                        )
                    )
                    .foregroundStyle(
                        .green
                    )

                } else if index ==
                            points.count - 1 {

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
                        .red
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
                        CartographerTheme.primary
                    )
                }
            }

            VStack(
                alignment: .leading,
                spacing: 3
            ) {

                Text(
                    index == 0
                    ? "Start Point"
                    : index ==
                        points.count - 1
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
                .font(.caption)
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
            }

            Spacer()

            Button {

                points.remove(
                    at: index
                )

            } label: {

                Image(
                    systemName:
                        "minus.circle.fill"
                )
                .font(
                    .system(
                        size: 21
                    )
                )
                .foregroundStyle(
                    .red
                )
            }
            .buttonStyle(.plain)
        }
        .padding(
            .horizontal,
            15
        )
        .padding(
            .vertical,
            11
        )
    }
}


// MARK: - Save

private extension EditRouteView {

    var saveButton: some View {

        Button {

            saveChanges()

        } label: {

            HStack(spacing: 8) {

                Image(
                    systemName:
                        "checkmark"
                )

                Text(
                    "Save Changes"
                )
                .font(
                    .system(
                        size: 14,
                        weight: .bold
                    )
                )
            }
            .foregroundStyle(.white)
            .frame(
                maxWidth: .infinity
            )
            .frame(height: 54)
            .background(
                CartographerTheme.primaryGradient
            )
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 17,
                    style: .continuous
                )
            )
            .shadow(
                color:
                    CartographerTheme.primary
                        .opacity(0.25),
                radius: 10,
                y: 5
            )
        }
        .buttonStyle(.plain)
        .disabled(
            !canSave
        )
        .opacity(
            canSave ? 1 : 0.5
        )
    }
}


// MARK: - Helpers

private extension EditRouteView {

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
                    size: 13,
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

    @MainActor
    func saveChanges() {

        let cleanedName =
            routeName.trimmingCharacters(
                in: .whitespacesAndNewlines
            )

        guard !cleanedName.isEmpty else {
            return
        }

        guard points.count >= 2 else {
            return
        }

        // Update route
        route.name = cleanedName
        route.distance = distance
        route.estimatedTime = estimatedTime

        // Remove old points
        let oldPoints =
            route.points

        for oldPoint in oldPoints {

            modelContext.delete(
                oldPoint
            )
        }

        // Create new points
        var newPoints:
            [RoutePointModel] = []

        for (
            index,
            point
        ) in points.enumerated() {

            let newPoint =
                RoutePointModel(
                    latitude:
                        point.latitude,
                    longitude:
                        point.longitude,
                    order: index,
                    route: route
                )

            newPoints.append(
                newPoint
            )

            modelContext.insert(
                newPoint
            )
        }

        route.points =
            newPoints

        do {

            try modelContext.saveReporting(.updated(.route, route.name))
            dismiss()
        } catch {
            modelContext.rollback()
            saveFailed = true

            print(
                "❌ Failed to update route: \(error.localizedDescription)"
            )
        }
    }
}


// MARK: - Draft Point

private struct DraftRoutePoint:
    Identifiable {

    let id: UUID

    var latitude: Double
    var longitude: Double

    init(
        id: UUID = UUID(),
        latitude: Double,
        longitude: Double
    ) {

        self.id = id
        self.latitude = latitude
        self.longitude = longitude
    }
}


// MARK: - Preview

#Preview("Edit Route") {

    EditRoutePreview()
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


private struct EditRoutePreview:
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
                distance: 187,
                estimatedTime: 133,
                map: map
            )

        let point1 =
            RoutePointModel(
                latitude: 30.7352,
                longitude: 79.0669,
                order: 0,
                route: newRoute
            )

        let point2 =
            RoutePointModel(
                latitude: 30.7365,
                longitude: 79.0675,
                order: 1,
                route: newRoute
            )

        let point3 =
            RoutePointModel(
                latitude: 30.7375,
                longitude: 79.0690,
                order: 2,
                route: newRoute
            )

        newRoute.points = [
            point1,
            point2,
            point3
        ]

        self.route =
            newRoute
    }

    @State private var saveFailed = false
    var body: some View {

        EditRouteView(
            route: route
        )
    }
}
