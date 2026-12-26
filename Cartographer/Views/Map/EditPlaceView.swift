//
//  EditPlaceView.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 31/08/26.
//

import SwiftUI
import SwiftData
import MapKit

struct EditPlaceView: View {

    // MARK: - Place

    let place: PlaceModel

    // MARK: - Environment

    @Environment(\.dismiss)
    private var dismiss

    @Environment(\.modelContext)
    private var modelContext

    // MARK: - State

    @State private var name: String
    @State private var category: String
    @State private var notes: String

    @State private var latitude: String
    @State private var longitude: String

    @State private var showLocationPicker = false
    @State private var selectedCoordinate: CLLocationCoordinate2D?

    @State private var showError = false
    @State private var errorMessage = ""

    @State private var draft = PinDraft()

    // MARK: - Categories

    private let categories = [
        "Food",
        "Coffee",
        "Hotel",
        "Nature",
        "Temple",
        "Shopping",
        "Travel",
        "Work",
        "Other"
    ]

    // MARK: - Init

    init(place: PlaceModel) {

        self.place = place
        _draft = State(initialValue: PinDraft(place))

        _name = State(
            initialValue: place.name
        )

        _category = State(
            initialValue: place.category
        )

        _notes = State(
            initialValue: place.notes
        )

        _latitude = State(
            initialValue: String(
                format: "%.6f",
                place.latitude
            )
        )

        _longitude = State(
            initialValue: String(
                format: "%.6f",
                place.longitude
            )
        )
    }

    // MARK: - Body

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
                        spacing: 24
                    ) {

                        headerSection

                        nameSection

                        categorySection

                    PinEditor(draft: $draft)

                        notesSection

                        locationSection

                        saveButton
                        .disabled(draft.loading)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 35)
                }
            }

            .navigationTitle("Edit Place")
            .navigationBarTitleDisplayMode(.inline)

            .toolbar {

                ToolbarItem(
                    placement: .topBarLeading
                ) {

                    Button("Cancel") {

                        dismiss()
                    }
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                    )
                }
            }

            // MARK: Location Picker

            .sheet(
                isPresented: $showLocationPicker
            ) {

                LocationPickerView(
                    initialCoordinate:
                        CLLocationCoordinate2D(
                            latitude:
                                Double(
                                    latitude
                                ) ?? place.latitude,
                            longitude:
                                Double(
                                    longitude
                                ) ?? place.longitude
                        )
                ) { coordinate in

                    latitude = String(
                        format: "%.6f",
                        coordinate.latitude
                    )

                    longitude = String(
                        format: "%.6f",
                        coordinate.longitude
                    )

                    selectedCoordinate =
                        coordinate
                }
            }

            // MARK: Error Alert

            .alert(
                "Invalid Information",
                isPresented: $showError
            ) {

                Button("OK") {}
            } message: {

                Text(errorMessage)
            }
        }
    }
}


// MARK: - Header

private extension EditPlaceView {

    var headerSection: some View {

        VStack(
            alignment: .leading,
            spacing: 8
        ) {

            HStack(spacing: 12) {

                ZStack {

                    RoundedRectangle(
                        cornerRadius: 16,
                        style: .continuous
                    )
                    .fill(
                        CartographerTheme.primary
                            .opacity(0.12)
                    )
                    .frame(
                        width: 54,
                        height: 54
                    )

                    Image(
                        systemName:
                            categoryIcon(
                                for: category
                            )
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

                VStack(
                    alignment: .leading,
                    spacing: 4
                ) {

                    Text("Edit Place")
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

                    Text(
                        "Update your saved place details."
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
                }

                Spacer()
            }
        }
    }
}


// MARK: - Name

private extension EditPlaceView {

    var nameSection: some View {

        VStack(
            alignment: .leading,
            spacing: 10
        ) {

            sectionTitle(
                "Place Name",
                icon: "mappin.and.ellipse"
            )

            TextField(
                "Enter place name",
                text: $name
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
            .padding(.horizontal, 16)
            .frame(height: 52)
            .background(
                .ultraThinMaterial
            )
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 16,
                    style: .continuous
                )
            )
        }
    }
}


// MARK: - Category

private extension EditPlaceView {

    var categorySection: some View {

        VStack(
            alignment: .leading,
            spacing: 12
        ) {

            sectionTitle(
                "Category",
                icon: "square.grid.2x2.fill"
            )

            LazyVGrid(
                columns: [
                    GridItem(
                        .flexible(),
                        spacing: 10
                    ),
                    GridItem(
                        .flexible(),
                        spacing: 10
                    ),
                    GridItem(
                        .flexible(),
                        spacing: 10
                    )
                ],
                spacing: 10
            ) {

                ForEach(
                    categories,
                    id: \.self
                ) { item in

                    categoryButton(
                        item
                    )
                }
            }
        }
    }


    func categoryButton(
        _ item: String
    ) -> some View {

        let isSelected =
            category == item

        return Button {

            withAnimation(
                .easeInOut(duration: 0.2)
            ) {

                category = item
            }

        } label: {

            VStack(spacing: 7) {

                Image(
                    systemName:
                        categoryIcon(
                            for: item
                        )
                )
                .font(
                    .system(
                        size: 17,
                        weight: .semibold
                    )
                )

                Text(item)
                    .font(
                        .system(
                            size: 11,
                            weight: .semibold
                        )
                    )
                    .lineLimit(1)
            }
            .foregroundStyle(
                isSelected
                ? .white
                : CartographerTheme.textPrimary
            )
            .frame(
                maxWidth: .infinity
            )
            .frame(height: 72)
            .background {

                if isSelected {

                    RoundedRectangle(
                        cornerRadius: 16,
                        style: .continuous
                    )
                    .fill(
                        CartographerTheme.primary
                    )

                } else {

                    RoundedRectangle(
                        cornerRadius: 16,
                        style: .continuous
                    )
                    .fill(
                        .ultraThinMaterial
                    )
                }
            }
            .overlay {

                if !isSelected {

                    RoundedRectangle(
                        cornerRadius: 16,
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
        .buttonStyle(.plain)
    }
}


// MARK: - Notes

private extension EditPlaceView {

    var notesSection: some View {

        VStack(
            alignment: .leading,
            spacing: 10
        ) {

            sectionTitle(
                "Notes",
                icon: "note.text"
            )

            ZStack(
                alignment: .topLeading
            ) {

                RoundedRectangle(
                    cornerRadius: 18,
                    style: .continuous
                )
                .fill(
                    .ultraThinMaterial
                )

                TextEditor(
                    text: $notes
                )
                .font(
                    .system(
                        size: 14
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )
                .scrollContentBackground(
                    .hidden
                )
                .padding(10)

                if notes.isEmpty {

                    Text(
                        "Add notes about this place..."
                    )
                    .font(
                        .system(
                            size: 14
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                            .opacity(0.7)
                    )
                    .padding(
                        .horizontal,
                        16
                    )
                    .padding(
                        .top,
                        17
                    )
                    .allowsHitTesting(false)
                }
            }
            .frame(height: 135)
        }
    }
}


// MARK: - Location

private extension EditPlaceView {

    var locationSection: some View {

        VStack(
            alignment: .leading,
            spacing: 12
        ) {

            sectionTitle(
                "Location",
                icon: "location.fill"
            )

            // MARK: Pick Location Button

            Button {

                showLocationPicker = true

            } label: {

                HStack(spacing: 12) {

                    ZStack {

                        Circle()
                            .fill(
                                CartographerTheme.primary
                                    .opacity(0.12)
                            )
                            .frame(
                                width: 44,
                                height: 44
                            )

                        Image(
                            systemName:
                                "map.fill"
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

                    VStack(
                        alignment: .leading,
                        spacing: 3
                    ) {

                        Text(
                            "Pick Location on Map"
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
                            "Tap anywhere on the map to choose a location"
                        )
                        .font(
                            .system(
                                size: 11
                            )
                        )
                        .foregroundStyle(
                            CartographerTheme.textSecondary
                        )
                        .lineLimit(1)
                    }

                    Spacer()

                    Image(
                        systemName:
                            "chevron.right"
                    )
                    .font(
                        .system(
                            size: 12,
                            weight: .bold
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                    )
                }
                .padding(.horizontal, 15)
                .frame(height: 72)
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

            // MARK: Coordinates

            HStack(spacing: 10) {

                coordinateField(
                    title: "Latitude",
                    text: $latitude
                )

                coordinateField(
                    title: "Longitude",
                    text: $longitude
                )
            }

            if selectedCoordinate != nil {

                HStack(spacing: 6) {

                    Image(
                        systemName:
                            "checkmark.circle.fill"
                    )

                    Text(
                        "Location selected from map"
                    )
                }
                .font(
                    .system(
                        size: 11,
                        weight: .medium
                    )
                )
                .foregroundStyle(
                    CartographerTheme.primary
                )
                .padding(.top, 2)
            }
        }
    }


    func coordinateField(
        title: String,
        text: Binding<String>
    ) -> some View {

        VStack(
            alignment: .leading,
            spacing: 7
        ) {

            Text(title)
                .font(
                    .system(
                        size: 11,
                        weight: .medium
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )

            TextField(
                title,
                text: text
            )
            .font(
                .system(
                    size: 12,
                    weight: .medium,
                    design: .monospaced
                )
            )
            .keyboardType(
                .numbersAndPunctuation
            )
            .foregroundStyle(
                CartographerTheme.textPrimary
            )
            .padding(.horizontal, 13)
            .frame(height: 46)
            .background(
                .ultraThinMaterial
            )
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 14,
                    style: .continuous
                )
            )
        }
        .frame(
            maxWidth: .infinity
        )
    }
}


// MARK: - Save

private extension EditPlaceView {

    var saveButton: some View {

        Button {

            savePlace()

        } label: {

            HStack(spacing: 9) {

                Image(
                    systemName:
                        "checkmark.circle.fill"
                )
                .font(
                    .system(
                        size: 17,
                        weight: .semibold
                    )
                )

                Text("Save Changes")
                    .font(
                        .system(
                            size: 15,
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
                radius: 12,
                y: 6
            )
        }
        .buttonStyle(.plain)
    }
}


// MARK: - Save Logic

private extension EditPlaceView {

    @MainActor
    func savePlace() {
        guard !draft.loading else { return }

        let cleanedName =
            name.trimmingCharacters(
                in: .whitespacesAndNewlines
            )

        guard !cleanedName.isEmpty else {

            errorMessage =
                "Please enter a place name."

            showError = true

            return
        }

        guard let latitudeValue =
                Double(latitude),
              let longitudeValue =
                Double(longitude)
        else {

            errorMessage =
                "Please enter valid latitude and longitude values."

            showError = true

            return
        }

        guard (-90...90)
                .contains(latitudeValue)
        else {

            errorMessage =
                "Latitude must be between -90 and 90."

            showError = true

            return
        }

        guard (-180...180)
                .contains(longitudeValue)
        else {

            errorMessage =
                "Longitude must be between -180 and 180."

            showError = true

            return
        }

        draft.apply(to: place)
        if abs(place.latitude - latitudeValue) > 0.000001 || abs(place.longitude - longitudeValue) > 0.000001 {
            place.address = nil
        }

        place.name =
            cleanedName

        place.category =
            category

        place.notes =
            notes.trimmingCharacters(
                in: .whitespacesAndNewlines
            )

        place.latitude =
            latitudeValue

        place.longitude =
            longitudeValue

        do {

            try modelContext.saveReporting(.updated(.place, place.name))

            dismiss()

        } catch {
            modelContext.rollback()

            errorMessage =
                "Unable to save changes.\n\n\(error.localizedDescription)"

            showError = true

            print(
                "❌ Failed to save place: \(error)"
            )
        }
    }
}


// MARK: - Helpers

private extension EditPlaceView {

    func sectionTitle(
        _ title: String,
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
}


// MARK: - Location Picker

struct LocationPickerView: View {
    private var preferences = MapPreferences()

    // MARK: - Environment

    @Environment(\.dismiss)
    private var dismiss

    // MARK: - Properties

    let initialCoordinate:
        CLLocationCoordinate2D

    let onLocationSelected:
        (CLLocationCoordinate2D) -> Void

    // MARK: - State

    @State private var position:
        MapCameraPosition

    @State private var selectedCoordinate:
        CLLocationCoordinate2D?

    // MARK: - Init

    init(
        initialCoordinate:
            CLLocationCoordinate2D,
        onLocationSelected:
            @escaping (
                CLLocationCoordinate2D
            ) -> Void
    ) {

        self.initialCoordinate =
            initialCoordinate

        self.onLocationSelected =
            onLocationSelected

        let region =
            MKCoordinateRegion(
                center:
                    initialCoordinate,
                span:
                    MKCoordinateSpan(
                        latitudeDelta: 0.03,
                        longitudeDelta: 0.03
                    )
            )

        _position =
            State(
                initialValue:
                    .region(region)
            )

        _selectedCoordinate =
            State(
                initialValue:
                    initialCoordinate
            )
    }

    // MARK: - Body

    var body: some View {

        NavigationStack {

            ZStack {

                Map(
                    position: $position
                ) {

                    if preferences.showUser { UserAnnotation() }

                    if let coordinate =
                        selectedCoordinate {

                        Annotation(
                            "Selected Location",
                            coordinate:
                                coordinate
                        ) {

                            selectedMarker
                        }
                    }
                }
                .mapStyle(preferences.mapStyle)
                .mapControls { if preferences.compass { MapCompass() } }
                .ignoresSafeArea(
                    edges: .bottom
                )
                .simultaneousGesture(
                    SpatialTapGesture()
                        .onEnded { value in

                            // MapReader is required for
                            // screen-to-coordinate conversion.
                        }
                )

                // MARK: Center Selection

                centerSelectionIndicator

                // MARK: Instructions

                VStack {

                    instructionCard

                    Spacer()

                    coordinateCard
                }
                .padding(
                    .horizontal,
                    16
                )
                .padding(
                    .top,
                    10
                )
                .padding(
                    .bottom,
                    20
                )
            }

            .navigationTitle(
                "Pick Location"
            )
            .navigationBarTitleDisplayMode(
                .inline
            )

            .toolbar {

                ToolbarItem(
                    placement:
                        .topBarLeading
                ) {

                    Button("Cancel") {

                        dismiss()
                    }
                }

                ToolbarItem(
                    placement:
                        .topBarTrailing
                ) {

                    Button("Use Location") {

                        if let coordinate =
                            selectedCoordinate {

                            onLocationSelected(
                                coordinate
                            )

                            dismiss()
                        }
                    }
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
            }
        }
    }
}


// MARK: - Location Picker UI

private extension LocationPickerView {

    var selectedMarker: some View {

        ZStack {

            Circle()
                .fill(
                    CartographerTheme.primary
                )
                .frame(
                    width: 48,
                    height: 48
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
                    "mappin"
            )
            .font(
                .system(
                    size: 20,
                    weight: .bold
                )
            )
            .foregroundStyle(.white)
        }
    }


    var centerSelectionIndicator:
        some View {

        VStack(spacing: 0) {

            Image(
                systemName:
                    "plus"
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
            .frame(
                width: 42,
                height: 42
            )
            .background(
                .ultraThinMaterial
            )
            .clipShape(
                Circle()
            )
            .shadow(
                color:
                    .black.opacity(0.15),
                radius: 8,
                y: 4
            )

            Rectangle()
                .fill(
                    CartographerTheme.primary
                )
                .frame(
                    width: 2,
                    height: 16
                )
        }
        .allowsHitTesting(false)
    }


    var instructionCard: some View {

        HStack(spacing: 10) {

            Image(
                systemName:
                    "hand.tap.fill"
            )
            .foregroundStyle(
                CartographerTheme.primary
            )

            Text(
                "Move the map and place the marker at your desired location."
            )
            .font(
                .system(
                    size: 12,
                    weight: .medium
                )
            )
            .foregroundStyle(
                CartographerTheme.textPrimary
            )
            .lineLimit(2)
        }
        .padding(
            .horizontal,
            14
        )
        .frame(
            minHeight: 48
        )
        .background(
            .ultraThinMaterial
        )
        .clipShape(
            RoundedRectangle(
                cornerRadius: 16,
                style: .continuous
            )
        )
        .shadow(
            color:
                .black.opacity(0.10),
            radius: 10,
            y: 4
        )
    }


    var coordinateCard: some View {

        VStack(
            alignment: .leading,
            spacing: 5
        ) {

            Text("Selected Coordinates")
                .font(
                    .system(
                        size: 11,
                        weight: .medium
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )

            if let coordinate =
                selectedCoordinate {

                Text(
                    String(
                        format:
                            "%.6f, %.6f",
                        coordinate.latitude,
                        coordinate.longitude
                    )
                )
                .font(
                    .system(
                        size: 14,
                        weight: .semibold,
                        design: .monospaced
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )
            }
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        .padding(15)
        .background(
            .ultraThinMaterial
        )
        .clipShape(
            RoundedRectangle(
                cornerRadius: 17,
                style: .continuous
            )
        )
        .shadow(
            color:
                .black.opacity(0.10),
            radius: 10,
            y: 4
        )
    }
}


// MARK: - Preview

#Preview("Edit Place") {

    EditPlacePreview()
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


private struct EditPlacePreview:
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
                    "Beautiful temple surrounded by the Himalayas.",
                latitude:
                    30.7352,
                longitude:
                    79.0669,
                map:
                    map
            )
    }

    var body: some View {

        EditPlaceView(
            place: place
        )
    }
}
