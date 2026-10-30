//
//  PlaceDetailView.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 31/08/26.
//

import SwiftUI
import SwiftData
import MapKit
import UIKit

struct PlaceDetailView: View {

    // MARK: - Place

    let place: PlaceModel

    // MARK: - Environment

    @Environment(\.dismiss)
    private var dismiss

    @Environment(\.modelContext)
    private var modelContext

    // MARK: - State

    @State private var cameraPosition: MapCameraPosition = .automatic
    @State private var showDeleteAlert = false
    @State private var showEditPlace = false

    // MARK: - Body

    var body: some View {

        ZStack {

            // MARK: Background

            CartographerTheme.background
                .ignoresSafeArea()

            ScrollView(
                showsIndicators: false
            ) {

                VStack(
                    spacing: 0
                ) {

                    // MARK: Map

                    mapSection

                    // MARK: Content

                    VStack(
                        alignment: .leading,
                        spacing: 22
                    ) {

                        placeHeader

                        actionButtons

                        informationSection

                        notesSection

                        coordinatesSection

                        deleteButton
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 40)
                }
            }

            // MARK: Top Navigation

            topNavigation
        }

        .navigationBarBackButtonHidden(true)

        // MARK: Delete Alert

        .alert(
            "Delete Place?",
            isPresented: $showDeleteAlert
        ) {

            Button(
                "Delete",
                role: .destructive
            ) {

                deletePlace()
            }

            Button(
                "Cancel",
                role: .cancel
            ) {}

        } message: {

            Text(
                "Are you sure you want to delete \(place.name)? This action cannot be undone."
            )
        }

        // MARK: Edit Place

        .sheet(
            isPresented: $showEditPlace
        ) {

            EditPlaceView(
                place: place
            )
        }

        // MARK: Camera + Recently Viewed

        .onAppear {

            cameraPosition = .region(
                MKCoordinateRegion(
                    center: CLLocationCoordinate2D(
                        latitude: place.latitude,
                        longitude: place.longitude
                    ),
                    span: MKCoordinateSpan(
                        latitudeDelta: 0.015,
                        longitudeDelta: 0.015
                    )
                )
            )

            // IMPORTANT:
            // RecentItemsManager expects PlaceModel,
            // not UUID.
            RecentItemsManager.shared.recordPlace(place)
        }
    }
}


// MARK: - Map Section

private extension PlaceDetailView {

    var mapSection: some View {

        Map(
            position: $cameraPosition
        ) {

            Annotation(
                place.name,
                coordinate: CLLocationCoordinate2D(
                    latitude: place.latitude,
                    longitude: place.longitude
                )
            ) {

                placeMarker
            }
        }
        .mapStyle(
            .standard(
                elevation: .realistic
            )
        )
        .frame(
            height: 310
        )
        .overlay {

            LinearGradient(
                colors: [
                    .clear,
                    CartographerTheme.background
                        .opacity(0.90)
                ],
                startPoint: .center,
                endPoint: .bottom
            )
        }
        .overlay(alignment: .bottom) {

            HStack(spacing: 8) {

                Image(
                    systemName: "location.fill"
                )
                .font(
                    .system(
                        size: 11,
                        weight: .semibold
                    )
                )

                Text(
                    "Saved Location"
                )
                .font(
                    .system(
                        size: 11,
                        weight: .semibold
                    )
                )
            }
            .foregroundStyle(
                CartographerTheme.textPrimary
            )
            .padding(
                .horizontal,
                13
            )
            .frame(height: 34)
            .background(
                .ultraThinMaterial
            )
            .clipShape(
                Capsule()
            )
            .shadow(
                color: .black.opacity(0.12),
                radius: 8,
                y: 4
            )
            .padding(.bottom, 15)
        }
        .ignoresSafeArea(
            edges: .top
        )
    }
}


// MARK: - Marker

private extension PlaceDetailView {

    var placeMarker: some View {

        VStack(
            spacing: 0
        ) {

            ZStack {

                Circle()
                    .fill(
                        CartographerTheme.primary
                    )
                    .frame(
                        width: 52,
                        height: 52
                    )
                    .shadow(
                        color:
                            CartographerTheme.primary
                            .opacity(0.35),
                        radius: 10,
                        y: 5
                    )

                Image(
                    systemName:
                        categoryIcon(
                            for: place.category
                        )
                )
                .font(
                    .system(
                        size: 22,
                        weight: .bold
                    )
                )
                .foregroundStyle(.white)
            }

            Image(
                systemName: "triangle.fill"
            )
            .font(
                .system(size: 11)
            )
            .foregroundStyle(
                CartographerTheme.primary
            )
            .rotationEffect(
                .degrees(180)
            )
            .offset(y: -3)
        }
    }
}


// MARK: - Top Navigation

private extension PlaceDetailView {

    var topNavigation: some View {

        VStack {

            HStack {

                // MARK: Back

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
                    .shadow(
                        color:
                            .black.opacity(0.12),
                        radius: 7,
                        y: 3
                    )
                }
                .buttonStyle(.plain)

                Spacer()

                HStack(spacing: 10) {

                    // MARK: Favorite

                    Button {

                        toggleFavorite()

                    } label: {

                        Image(
                            systemName:
                                place.isFavorite
                                ? "heart.fill"
                                : "heart"
                        )
                        .font(
                            .system(
                                size: 17,
                                weight: .semibold
                            )
                        )
                        .foregroundStyle(
                            place.isFavorite
                            ? .red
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
                        .shadow(
                            color:
                                .black.opacity(0.12),
                            radius: 7,
                            y: 3
                        )
                    }
                    .buttonStyle(.plain)

                    // MARK: More

                    Button {

                        showEditPlace = true

                    } label: {

                        Image(
                            systemName: "ellipsis"
                        )
                        .font(
                            .system(
                                size: 17,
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
                        .shadow(
                            color:
                                .black.opacity(0.12),
                            radius: 7,
                            y: 3
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)

            Spacer()
        }
    }
}


// MARK: - Place Header

private extension PlaceDetailView {

    var placeHeader: some View {

        VStack(
            alignment: .leading,
            spacing: 12
        ) {

            HStack {

                VStack(
                    alignment: .leading,
                    spacing: 5
                ) {

                    HStack(
                        spacing: 7
                    ) {

                        Text(place.name)
                            .font(
                                .system(
                                    size: 27,
                                    weight: .bold,
                                    design: .rounded
                                )
                            )
                            .foregroundStyle(
                                CartographerTheme.textPrimary
                            )
                            .lineLimit(2)

                        if place.isFavorite {

                            Image(
                                systemName:
                                    "heart.fill"
                            )
                            .font(
                                .system(
                                    size: 13,
                                    weight: .semibold
                                )
                            )
                            .foregroundStyle(.red)
                        }
                    }

                    if let map = place.map {

                        HStack(spacing: 6) {

                            Image(
                                systemName: "map.fill"
                            )

                            Text(map.name)
                        }
                        .font(
                            .system(
                                size: 12,
                                weight: .medium
                            )
                        )
                        .foregroundStyle(
                            CartographerTheme.textSecondary
                        )
                    }
                }

                Spacer()

                categoryBadge
            }
        }
    }


    var categoryBadge: some View {

        VStack(spacing: 5) {

            Image(
                systemName:
                    categoryIcon(
                        for: place.category
                    )
            )
            .font(
                .system(
                    size: 17,
                    weight: .semibold
                )
            )

            Text(place.category)
                .font(
                    .system(
                        size: 10,
                        weight: .semibold
                    )
                )
        }
        .foregroundStyle(
            CartographerTheme.primary
        )
        .frame(
            width: 68,
            height: 68
        )
        .background(
            CartographerTheme.primary
                .opacity(0.10)
        )
        .clipShape(
            RoundedRectangle(
                cornerRadius: 18,
                style: .continuous
            )
        )
    }
}


// MARK: - Action Buttons

private extension PlaceDetailView {

    var actionButtons: some View {

        HStack(spacing: 10) {

            actionButton(
                title: "Directions",
                icon:
                    "arrow.triangle.turn.up.right.diamond.fill"
            ) {

                openInMaps()
            }

            actionButton(
                title: "Copy",
                icon: "doc.on.doc"
            ) {

                copyCoordinates()
            }
        }
    }


    func actionButton(
        title: String,
        icon: String,
        action: @escaping () -> Void
    ) -> some View {

        Button {

            action()

        } label: {

            HStack(spacing: 8) {

                Image(
                    systemName: icon
                )
                .font(
                    .system(
                        size: 14,
                        weight: .semibold
                    )
                )

                Text(title)
                    .font(
                        .system(
                            size: 13,
                            weight: .semibold
                        )
                    )
            }
            .foregroundStyle(
                CartographerTheme.primary
            )
            .frame(
                maxWidth: .infinity
            )
            .frame(height: 48)
            .background(
                CartographerTheme.primary
                    .opacity(0.10)
            )
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 15,
                    style: .continuous
                )
            )
        }
        .buttonStyle(.plain)
    }
}


// MARK: - Information

private extension PlaceDetailView {

    var informationSection: some View {

        VStack(
            alignment: .leading,
            spacing: 14
        ) {

            sectionHeader(
                title: "Place Information",
                icon: "info.circle.fill"
            )

            VStack(spacing: 0) {

                informationRow(
                    title: "Category",
                    value: place.category,
                    icon:
                        categoryIcon(
                            for: place.category
                        )
                )

                Divider()
                    .padding(.leading, 48)

                informationRow(
                    title: "Saved",
                    value:
                        formattedDate(
                            place.createdAt
                        ),
                    icon: "calendar"
                )

                if let map = place.map {

                    Divider()
                        .padding(.leading, 48)

                    informationRow(
                        title: "Map",
                        value: map.name,
                        icon: "map"
                    )
                }

                Divider()
                    .padding(.leading, 48)

                informationRow(
                    title: "Favorite",
                    value:
                        place.isFavorite
                        ? "Yes"
                        : "No",
                    icon:
                        place.isFavorite
                        ? "heart.fill"
                        : "heart"
                )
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
        }
    }


    func informationRow(
        title: String,
        value: String,
        icon: String
    ) -> some View {

        HStack(spacing: 13) {

            Image(
                systemName: icon
            )
            .font(
                .system(
                    size: 15,
                    weight: .medium
                )
            )
            .foregroundStyle(
                title == "Favorite" && place.isFavorite
                ? .red
                : CartographerTheme.primary
            )
            .frame(
                width: 34,
                height: 34
            )
            .background(
                CartographerTheme.primary
                    .opacity(0.09)
            )
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 10,
                    style: .continuous
                )
            )

            VStack(
                alignment: .leading,
                spacing: 3
            ) {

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

                Text(value)
                    .font(
                        .system(
                            size: 13,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textPrimary
                    )
                    .lineLimit(1)
            }

            Spacer()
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


// MARK: - Notes

private extension PlaceDetailView {

    @ViewBuilder
    var notesSection: some View {

        if !place.notes
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            )
            .isEmpty {

            VStack(
                alignment: .leading,
                spacing: 14
            ) {

                sectionHeader(
                    title: "Notes",
                    icon: "note.text"
                )

                Text(place.notes)
                    .font(
                        .system(
                            size: 14,
                            weight: .regular
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textPrimary
                    )
                    .lineSpacing(4)
                    .frame(
                        maxWidth: .infinity,
                        alignment: .leading
                    )
                    .padding(17)
                    .background(
                        .ultraThinMaterial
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
}


// MARK: - Coordinates

private extension PlaceDetailView {

    var coordinatesSection: some View {

        VStack(
            alignment: .leading,
            spacing: 14
        ) {

            sectionHeader(
                title: "Coordinates",
                icon: "location.north.fill"
            )

            HStack(spacing: 0) {

                coordinateItem(
                    title: "Latitude",
                    value:
                        String(
                            format: "%.6f",
                            place.latitude
                        )
                )

                Divider()
                    .frame(height: 42)

                coordinateItem(
                    title: "Longitude",
                    value:
                        String(
                            format: "%.6f",
                            place.longitude
                        )
                )
            }
            .frame(
                maxWidth: .infinity
            )
            .padding(
                .vertical,
                16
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
        }
    }


    func coordinateItem(
        title: String,
        value: String
    ) -> some View {

        VStack(
            alignment: .leading,
            spacing: 5
        ) {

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

            Text(value)
                .font(
                    .system(
                        size: 12,
                        weight: .medium,
                        design: .monospaced
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        .padding(.horizontal, 17)
    }
}


// MARK: - Delete

private extension PlaceDetailView {

    var deleteButton: some View {

        Button {

            showDeleteAlert = true

        } label: {

            HStack(spacing: 8) {

                Image(
                    systemName: "trash"
                )

                Text("Delete Place")
                    .font(
                        .system(
                            size: 13,
                            weight: .semibold
                        )
                    )
            }
            .foregroundStyle(.red)
            .frame(
                maxWidth: .infinity
            )
            .frame(height: 48)
            .background(
                Color.red.opacity(0.07)
            )
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 15,
                    style: .continuous
                )
            )
        }
        .buttonStyle(.plain)
    }
}


// MARK: - Helpers

private extension PlaceDetailView {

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


    func formattedDate(
        _ date: Date
    ) -> String {

        date.formatted(
            .dateTime
                .day()
                .month(.abbreviated)
                .year()
        )
    }


    func openInMaps() {

        let coordinate =
            CLLocationCoordinate2D(
                latitude:
                    place.latitude,
                longitude:
                    place.longitude
            )

        let mapItem =
            MKMapItem(
                location:
                    CLLocation(
                        latitude:
                            coordinate.latitude,
                        longitude:
                            coordinate.longitude
                    ),
                address: nil
            )

        mapItem.name =
            place.name

        mapItem.openInMaps(
            launchOptions: [
                MKLaunchOptionsDirectionsModeKey:
                    MKLaunchOptionsDirectionsModeDriving
            ]
        )
    }


    func copyCoordinates() {

        let text =
            String(
                format:
                    "%.6f, %.6f",
                place.latitude,
                place.longitude
            )

        UIPasteboard.general.string =
            text
    }


    func toggleFavorite() {

        place.isFavorite.toggle()

        do {

            try modelContext.save()

        } catch {

            print(
                "❌ Failed to update favorite: \(error)"
            )
        }
    }


    @MainActor
    func deletePlace() {

        if let map = place.map {

            map.placeCount =
                max(
                    0,
                    map.placeCount - 1
                )
        }

        modelContext.delete(
            place
        )

        do {

            try modelContext.save()

            dismiss()

        } catch {

            print(
                "❌ Failed to delete place: \(error)"
            )
        }
    }
}


// MARK: - Preview

#Preview("Place Detail") {

    PlaceDetailPreview()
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


private struct PlaceDetailPreview:
    View {

    private let place: PlaceModel

    init() {

        let map =
            MapModel(
                name: "Kedarnath Trip",
                placeCount: 1,
                routeCount: 0,
                thumbnailName:
                    "KedarnathTrip",
                isPinned: true,
                isFavorite: true
            )

        self.place =
            PlaceModel(
                name:
                    "Kedarnath Temple",
                category:
                    "Temple",
                notes:
                    "Beautiful temple surrounded by the Himalayas. A peaceful and spiritual place to visit.",
                latitude:
                    30.7352,
                longitude:
                    79.0669,
                isFavorite:
                    true, map:
                    map
            )
    }

    var body: some View {

        NavigationStack {

            PlaceDetailView(
                place: place
            )
        }
    }
}
