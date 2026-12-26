//
//  AddPlaceView.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 31/08/26.
//

import SwiftUI
import SwiftData
import CoreLocation

struct AddPlaceView: View {

    // MARK: - Properties

    let coordinate: CLLocationCoordinate2D
    let map: MapModel
    var suggestedName = ""

    // MARK: - Environment

    @Environment(\.modelContext)
    private var modelContext

    @Environment(\.dismiss)
    private var dismiss

    // MARK: - Form State

    @State private var placeName = ""
    @State private var selectedCategory = "Other"
    @State private var notes = ""

    @State private var isSaving = false
    @State private var showError = false
    @State private var errorMessage = ""

    @FocusState private var focusedField: Field?

    private enum Field {
        case name
        case notes
    }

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

    // MARK: - Body

    var body: some View {

        ZStack {

            CartographerTheme.background
                .ignoresSafeArea()

            ScrollView(
                .vertical,
                showsIndicators: false
            ) {

                VStack(
                    alignment: .leading,
                    spacing: 28
                ) {

                    header

                    nameSection

                    categorySection

                    PinEditor(draft: $draft)

                    locationSection

                    notesSection

                    saveButton
                        .disabled(draft.loading)
                        .padding(.top, 2)

                    Color.clear
                        .frame(height: 12)
                }
                .padding(.horizontal, 20)
                .padding(.top, 18)
                .padding(.bottom, 30)
            }
            .scrollDismissesKeyboard(
                .interactively
            )
        }
        .onAppear { if placeName.isEmpty { placeName = suggestedName } }
        .navigationBarHidden(true)
        .alert(
            "Unable to Save",
            isPresented: $showError
        ) {

            Button("OK") {
                showError = false
            }

        } message: {

            Text(errorMessage)
        }
    }
}

// MARK: - Header

private extension AddPlaceView {

    var header: some View {

        HStack(
            alignment: .top,
            spacing: 16
        ) {

            VStack(
                alignment: .leading,
                spacing: 7
            ) {

                HStack(spacing: 8) {

                    // Dynamic category icon
                    Image(
                        systemName:
                            categoryIcon(
                                selectedCategory
                            )
                    )
                    .font(
                        .system(
                            size: 23,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.primary
                    )
                    .contentTransition(
                        .symbolEffect(.replace)
                    )
                    .animation(
                        .spring(
                            response: 0.3,
                            dampingFraction: 0.7
                        ),
                        value: selectedCategory
                    )

                    Text("Add Place")
                        .font(
                            .system(
                                size: 30,
                                weight: .bold,
                                design: .rounded
                            )
                        )
                        .foregroundStyle(
                            CartographerTheme.textPrimary
                        )
                }

                HStack(spacing: 5) {

                    Text("Save to")
                        .foregroundStyle(
                            CartographerTheme.textSecondary
                        )

                    Text(map.name)
                        .foregroundStyle(
                            CartographerTheme.primary
                        )
                        .fontWeight(.semibold)
                }
                .font(
                    .system(
                        size: 14,
                        weight: .medium
                    )
                )
                .lineLimit(1)
            }

            Spacer()

            Button {

                dismiss()

            } label: {

                Image(systemName: "xmark")
                    .font(
                        .system(
                            size: 14,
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
                    .clipShape(Circle())
                    .overlay {

                        Circle()
                            .stroke(
                                CartographerTheme.divider,
                                lineWidth: 1
                            )
                    }
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - Place Name

private extension AddPlaceView {

    var nameSection: some View {

        VStack(
            alignment: .leading,
            spacing: 11
        ) {

            sectionHeader(
                title: "Place Name",
                icon: "textformat"
            )

            HStack(spacing: 13) {

                Image(
                    systemName:
                        "mappin.and.ellipse"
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
                .frame(width: 22)

                TextField(
                    "e.g. Kedarnath Temple",
                    text: $placeName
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
                .focused(
                    $focusedField,
                    equals: .name
                )
                .submitLabel(.next)
                .onSubmit {

                    focusedField = .notes
                }
            }
            .padding(.horizontal, 17)
            .frame(height: 58)
            .background(
                CartographerTheme.cardBackground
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
                    focusedField == .name
                    ? CartographerTheme.primary
                        .opacity(0.55)
                    : CartographerTheme.divider,
                    lineWidth:
                        focusedField == .name
                        ? 1.5
                        : 1
                )
            }
        }
    }
}

// MARK: - Category

private extension AddPlaceView {

    var categorySection: some View {

        VStack(
            alignment: .leading,
            spacing: 13
        ) {

            sectionHeader(
                title: "Category",
                icon: "square.grid.2x2.fill"
            )

            LazyVGrid(
                columns: [
                    GridItem(
                        .flexible(),
                        spacing: 12
                    ),
                    GridItem(
                        .flexible(),
                        spacing: 12
                    )
                ],
                spacing: 12
            ) {

                ForEach(
                    categories,
                    id: \.self
                ) { category in

                    categoryButton(category)
                }
            }
        }
    }

    func categoryButton(
        _ category: String
    ) -> some View {

        let selected =
            selectedCategory == category

        return Button {

            withAnimation(
                .spring(
                    response: 0.3,
                    dampingFraction: 0.75
                )
            ) {

                selectedCategory = category
            }

        } label: {

            HStack(spacing: 11) {

                ZStack {

                    RoundedRectangle(
                        cornerRadius: 10,
                        style: .continuous
                    )
                    .fill(
                        selected
                        ? CartographerTheme.primary
                            .opacity(0.14)
                        : CartographerTheme
                            .secondaryBackground
                    )
                    .frame(
                        width: 34,
                        height: 34
                    )

                    Image(
                        systemName:
                            categoryIcon(category)
                    )
                    .font(
                        .system(
                            size: 15,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(
                        selected
                        ? CartographerTheme.primary
                        : CartographerTheme.textSecondary
                    )
                }

                Text(category)
                    .font(
                        .system(
                            size: 14,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(
                        selected
                        ? CartographerTheme.primary
                        : CartographerTheme.textPrimary
                    )
                    .lineLimit(1)

                Spacer(minLength: 2)

                if selected {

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
                    .foregroundStyle(
                        CartographerTheme.primary
                    )
                    .transition(
                        .scale.combined(
                            with: .opacity
                        )
                    )
                }
            }
            .padding(.horizontal, 12)
            .frame(
                maxWidth: .infinity,
                minHeight: 58
            )
            .background(
                selected
                ? CartographerTheme.primary
                    .opacity(0.09)
                : CartographerTheme.cardBackground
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
                    selected
                    ? CartographerTheme.primary
                        .opacity(0.50)
                    : CartographerTheme.divider,
                    lineWidth:
                        selected
                        ? 1.5
                        : 1
                )
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Location

private extension AddPlaceView {

    var locationSection: some View {

        VStack(
            alignment: .leading,
            spacing: 13
        ) {

            sectionHeader(
                title: "Location",
                icon: "location.fill"
            )

            HStack(spacing: 15) {

                ZStack {

                    Circle()
                        .fill(
                            CartographerTheme.primary
                                .opacity(0.12)
                        )
                        .frame(
                            width: 50,
                            height: 50
                        )

                    Image(
                        systemName:
                            "mappin.and.ellipse"
                    )
                    .font(
                        .system(
                            size: 20,
                            weight: .bold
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

                    Text("Selected Location")
                        .font(
                            .system(
                                size: 15,
                                weight: .bold
                            )
                        )
                        .foregroundStyle(
                            CartographerTheme.textPrimary
                        )

                    Text(coordinateText)
                        .font(
                            .system(
                                size: 12,
                                weight: .medium,
                                design: .monospaced
                            )
                        )
                        .foregroundStyle(
                            CartographerTheme.textSecondary
                        )
                }

                Spacer()

                Image(
                    systemName:
                        "checkmark.circle.fill"
                )
                .font(
                    .system(
                        size: 20,
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.success
                )
            }
            .padding(16)
            .background(
                CartographerTheme.cardBackground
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
                    lineWidth: 1
                )
            }
        }
    }

    var coordinateText: String {

        String(
            format: "%.6f, %.6f",
            coordinate.latitude,
            coordinate.longitude
        )
    }
}

// MARK: - Notes

private extension AddPlaceView {

    var notesSection: some View {

        VStack(
            alignment: .leading,
            spacing: 13
        ) {

            sectionHeader(
                title: "Notes",
                icon: "note.text"
            )

            ZStack(
                alignment: .topLeading
            ) {

                TextEditor(
                    text: $notes
                )
                .font(
                    .system(
                        size: 15,
                        weight: .regular
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )
                .focused(
                    $focusedField,
                    equals: .notes
                )
                .scrollContentBackground(
                    .hidden
                )
                .padding(12)

                if notes.isEmpty {

                    Text(
                        "Add some notes about this place..."
                    )
                    .font(
                        .system(
                            size: 15,
                            weight: .regular
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                            .opacity(0.65)
                    )
                    .padding(
                        .horizontal,
                        17
                    )
                    .padding(
                        .top,
                        20
                    )
                    .allowsHitTesting(false)
                }
            }
            .frame(
                minHeight: 135
            )
            .background(
                CartographerTheme.cardBackground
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
                    focusedField == .notes
                    ? CartographerTheme.primary
                        .opacity(0.55)
                    : CartographerTheme.divider,
                    lineWidth:
                        focusedField == .notes
                        ? 1.5
                        : 1
                )
            }
        }
    }
}

// MARK: - Save Button

private extension AddPlaceView {

    var saveButton: some View {

        Button {

            focusedField = nil

            savePlace()

        } label: {

            HStack(spacing: 10) {

                if isSaving {

                    ProgressView()
                        .tint(.white)

                } else {

                    Image(
                        systemName:
                            "checkmark.circle.fill"
                    )
                    .font(
                        .system(
                            size: 18,
                            weight: .bold
                        )
                    )
                }

                Text(
                    isSaving
                    ? "Saving Place..."
                    : "Save Place"
                )
                .font(
                    .system(
                        size: 16,
                        weight: .bold
                    )
                )
            }
            .foregroundStyle(.white)
            .frame(
                maxWidth: .infinity
            )
            .frame(height: 58)
            .background {

                if isNameEmpty {

                    RoundedRectangle(
                        cornerRadius: 18,
                        style: .continuous
                    )
                    .fill(
                        CartographerTheme
                            .textSecondary
                            .opacity(0.35)
                    )

                } else {

                    RoundedRectangle(
                        cornerRadius: 18,
                        style: .continuous
                    )
                    .fill(
                        CartographerTheme
                            .primaryGradient
                    )
                }
            }
            .overlay {

                RoundedRectangle(
                    cornerRadius: 18,
                    style: .continuous
                )
                .stroke(
                    Color.white.opacity(0.18),
                    lineWidth: 1
                )
            }
            .shadow(
                color:
                    isNameEmpty
                    ? .clear
                    : CartographerTheme.primary
                        .opacity(0.28),
                radius: 14,
                y: 7
            )
        }
        .buttonStyle(.plain)
        .disabled(
            isNameEmpty || isSaving
        )
    }

    var isNameEmpty: Bool {

        placeName
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            )
            .isEmpty
    }
}

// MARK: - Save Place

private extension AddPlaceView {

    @MainActor
    func savePlace() {
        guard !draft.loading else { return }

        let cleanedName =
            placeName.trimmingCharacters(
                in: .whitespacesAndNewlines
            )

        guard !cleanedName.isEmpty else {
            return
        }

        isSaving = true

        let cleanedNotes =
            notes.trimmingCharacters(
                in: .whitespacesAndNewlines
            )

        let place = PlaceModel(
            name: cleanedName,
            category: selectedCategory,
            notes: cleanedNotes,
            latitude: coordinate.latitude,
            longitude: coordinate.longitude,
            map: map
        )

        draft.apply(to: place)
        modelContext.insert(place)

        map.placeCount += 1

        do {

            try modelContext.saveReporting(.created(.place, place.name))

            isSaving = false

            print(
                "✅ Place saved: \(cleanedName)"
            )

            dismiss()

        } catch {
            modelContext.rollback()

            isSaving = false

            print(
                "❌ Failed to save place: \(error)"
            )

            errorMessage =
                """
                The place could not be saved.

                \(error.localizedDescription)
                """

            showError = true
        }
    }
}

// MARK: - Section Header

private extension AddPlaceView {

    func sectionHeader(
        title: String,
        icon: String
    ) -> some View {

        HStack(spacing: 8) {

            Image(systemName: icon)
                .font(
                    .system(
                        size: 12,
                        weight: .bold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.primary
                )

            Text(title)
                .font(
                    .system(
                        size: 15,
                        weight: .bold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )
        }
    }
}

// MARK: - Category Icon

private extension AddPlaceView {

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
            return "mappin.circle.fill"
        }
    }
}

// MARK: - Preview

#Preview("Add Place") {

    let sampleMap = MapModel(
        name: "Kedarnath Trip",
        placeCount: 12,
        routeCount: 2,
        thumbnailName: "KedarnathTrip",
        isPinned: true
    )

    AddPlaceView(
        coordinate: CLLocationCoordinate2D(
            latitude: 30.7346,
            longitude: 79.0669
        ),
        map: sampleMap
    )
    .modelContainer(
        for: [
            MapModel.self,
            PlaceModel.self
        ],
        inMemory: true
    )
}
