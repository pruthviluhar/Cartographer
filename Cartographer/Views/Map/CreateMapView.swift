//
//  CreateMapView.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 31/08/26.
//


import SwiftUI
import SwiftData
import PhotosUI
import UIKit

struct CreateMapView: View {

    // MARK: - Environment

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    // MARK: - Form

    @State private var mapName = ""
    @State private var selectedThumbnail = "KedarnathTrip"
    @State private var isPinned = false
    @State private var isFavorite = false

    // MARK: - Personal Photo

    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var selectedPhotoData: Data?

    // MARK: - Thumbnail Options

    private let thumbnails = [
        "KedarnathTrip",
        "CoffeeShops",
        "WeekendHikes",
        "DreamDestinations",
        "WorkLocations"
    ]

    // MARK: - Body

    var body: some View {

        NavigationStack {

            ScrollView(showsIndicators: false) {

                VStack(
                    alignment: .leading,
                    spacing: 24
                ) {

                    // MARK: Header

                    VStack(
                        alignment: .leading,
                        spacing: 6
                    ) {

                        Text("Create a New Map")
                            .font(
                                .system(
                                    size: 26,
                                    weight: .bold,
                                    design: .rounded
                                )
                            )
                            .foregroundStyle(
                                CartographerTheme.textPrimary
                            )

                        Text(
                            "Organize your places and adventures."
                        )
                        .font(
                            .system(size: 13)
                        )
                        .foregroundStyle(
                            CartographerTheme.textSecondary
                        )
                    }


                    // MARK: Map Name

                    VStack(
                        alignment: .leading,
                        spacing: 9
                    ) {

                        Text("Map Name")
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

                        TextField(
                            "Enter map name",
                            text: $mapName
                        )
                        .font(
                            .system(size: 14)
                        )
                        .foregroundStyle(
                            CartographerTheme.textPrimary
                        )
                        .tint(
                            CartographerTheme.primary
                        )
                        .padding(.horizontal, 15)
                        .frame(height: 52)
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


                    // MARK: Thumbnail

                    VStack(
                        alignment: .leading,
                        spacing: 12
                    ) {

                        Text("Choose Thumbnail")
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

                        ScrollView(
                            .horizontal,
                            showsIndicators: false
                        ) {

                            HStack(spacing: 12) {

                                // Existing thumbnails

                                ForEach(
                                    thumbnails,
                                    id: \.self
                                ) { thumbnail in

                                    thumbnailButton(
                                        thumbnail
                                    )
                                }

                                // New option at the end

                                photoPickerButton
                            }
                        }
                    }


                    // MARK: Options

                    VStack(spacing: 12) {

                        Toggle(
                            isOn: $isPinned
                        ) {

                            HStack(spacing: 12) {

                                Image(
                                    systemName: "pin.fill"
                                )
                                .foregroundStyle(
                                    CartographerTheme.primary
                                )

                                VStack(
                                    alignment: .leading,
                                    spacing: 2
                                ) {

                                    Text("Pin Map")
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
                                        "Show this map at the top."
                                    )
                                    .font(
                                        .system(size: 11)
                                    )
                                    .foregroundStyle(
                                        CartographerTheme.textSecondary
                                    )
                                }
                            }
                        }
                        .tint(
                            CartographerTheme.primary
                        )


                        Toggle(
                            isOn: $isFavorite
                        ) {

                            HStack(spacing: 12) {

                                Image(
                                    systemName: "heart.fill"
                                )
                                .foregroundStyle(
                                    CartographerTheme.primary
                                )

                                VStack(
                                    alignment: .leading,
                                    spacing: 2
                                ) {

                                    Text("Favorite Map")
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
                                        "Add this map to favorites."
                                    )
                                    .font(
                                        .system(size: 11)
                                    )
                                    .foregroundStyle(
                                        CartographerTheme.textSecondary
                                    )
                                }
                            }
                        }
                        .tint(
                            CartographerTheme.primary
                        )
                    }
                    .padding(16)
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
                            CartographerTheme.divider,
                            lineWidth: 1
                        )
                    }


                    // MARK: Create Button

                    Button {

                        createMap()

                    } label: {

                        HStack(spacing: 8) {

                            Image(
                                systemName: "plus"
                            )

                            Text("Create Map")
                                .font(
                                    .system(
                                        size: 15,
                                        weight: .semibold
                                    )
                                )
                        }
                        .foregroundStyle(.white)
                        .frame(
                            maxWidth: .infinity
                        )
                        .frame(height: 52)
                        .background(
                            CartographerTheme.primaryGradient
                        )
                        .clipShape(
                            RoundedRectangle(
                                cornerRadius: 16,
                                style: .continuous
                            )
                        )
                    }
                    .buttonStyle(.plain)
                    .disabled(
                        mapName
                            .trimmingCharacters(
                                in: .whitespacesAndNewlines
                            )
                            .isEmpty
                    )
                    .opacity(
                        mapName
                            .trimmingCharacters(
                                in: .whitespacesAndNewlines
                            )
                            .isEmpty
                        ? 0.5
                        : 1
                    )
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 20)
            }
            .background(
                CartographerTheme.background
                    .ignoresSafeArea()
            )
            .navigationTitle("New Map")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {

                ToolbarItem(
                    placement: .topBarLeading
                ) {

                    Button("Cancel") {

                        dismiss()

                    }
                    .foregroundStyle(
                        CartographerTheme.primary
                    )
                }
            }

            // MARK: Photo Selection

            .onChange(
                of: selectedPhotoItem
            ) { _, newItem in

                loadSelectedPhoto(
                    newItem
                )
            }
        }
    }
}


// MARK: - Thumbnail UI

private extension CreateMapView {

    // MARK: Built-in Thumbnail

    func thumbnailButton(
        _ thumbnail: String
    ) -> some View {

        Button {

            // Select built-in image

            selectedThumbnail = thumbnail

            // Remove personal photo selection

            selectedPhotoItem = nil
            selectedPhotoData = nil

        } label: {

            ZStack {

                if UIImage(
                    named: thumbnail
                ) != nil {

                    Image(thumbnail)
                        .resizable()
                        .scaledToFill()

                } else {

                    LinearGradient(
                        colors: [
                            CartographerTheme.primary,
                            CartographerTheme.primary.opacity(
                                0.55
                            )
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }

                // Selection

                if selectedPhotoData == nil &&
                    selectedThumbnail == thumbnail {

                    RoundedRectangle(
                        cornerRadius: 16,
                        style: .continuous
                    )
                    .stroke(
                        CartographerTheme.primary,
                        lineWidth: 4
                    )

                    Image(
                        systemName:
                            "checkmark.circle.fill"
                    )
                    .font(
                        .system(
                            size: 22,
                            weight: .bold
                        )
                    )
                    .foregroundStyle(.white)
                    .shadow(
                        color: .black.opacity(0.3),
                        radius: 4
                    )
                }
            }
            .frame(
                width: 105,
                height: 80
            )
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 16,
                    style: .continuous
                )
            )
        }
        .buttonStyle(.plain)
    }


    // MARK: Choose From Photos

    var photoPickerButton: some View {

        PhotosPicker(
            selection: $selectedPhotoItem,
            matching: .images,
            photoLibrary: .shared()
        ) {

            ZStack {

                // Personal photo selected

                if let selectedPhotoData,
                   let image = UIImage(
                    data: selectedPhotoData
                   ) {

                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()

                } else {

                    // Normal Photos button

                    ZStack {

                        RoundedRectangle(
                            cornerRadius: 16,
                            style: .continuous
                        )
                        .fill(
                            CartographerTheme.secondaryBackground
                        )

                        VStack(
                            spacing: 6
                        ) {

                            Image(
                                systemName:
                                    "photo.badge.plus"
                            )
                            .font(
                                .system(
                                    size: 22,
                                    weight: .medium
                                )
                            )
                            .foregroundStyle(
                                CartographerTheme.primary
                            )

                            Text("Photos")
                                .font(
                                    .system(
                                        size: 11,
                                        weight: .semibold
                                    )
                                )
                                .foregroundStyle(
                                    CartographerTheme.textPrimary
                                )
                        }
                    }
                }

                // Selected photo checkmark

                if selectedPhotoData != nil {

                    Image(
                        systemName:
                            "checkmark.circle.fill"
                    )
                    .font(
                        .system(
                            size: 22,
                            weight: .bold
                        )
                    )
                    .foregroundStyle(.white)
                    .shadow(
                        color: .black.opacity(0.35),
                        radius: 4
                    )
                }
            }
            .frame(
                width: 105,
                height: 80
            )
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 16,
                    style: .continuous
                )
            )
            .overlay {

                if selectedPhotoData != nil {

                    RoundedRectangle(
                        cornerRadius: 16,
                        style: .continuous
                    )
                    .stroke(
                        CartographerTheme.primary,
                        lineWidth: 4
                    )
                }
            }
        }
        .buttonStyle(.plain)
    }
}


// MARK: - Photo Loading

private extension CreateMapView {

    func loadSelectedPhoto(
        _ item: PhotosPickerItem?
    ) {

        guard let item else {
            return
        }

        Task {

            do {

                let data = try await item.loadTransferable(
                    type: Data.self
                )

                guard let data else {
                    return
                }

                await MainActor.run {

                    selectedPhotoData = data

                    // Personal image is selected,
                    // so built-in selection is disabled.

                    selectedThumbnail = ""
                }

            } catch {

                print(
                    "❌ Failed to load selected photo:"
                )

                print(error)
            }
        }
    }
}


// MARK: - Create Map

private extension CreateMapView {

    @MainActor
    func createMap() {

        let cleanedName = mapName
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            )

        guard !cleanedName.isEmpty else {
            return
        }

        // Default thumbnail

        var thumbnailName = selectedThumbnail


        // MARK: Save Personal Photo

        if let selectedPhotoData {

            if let filename =
                CreateMapLocalImageStorage.save(
                    data: selectedPhotoData
                ) {

                thumbnailName =
                    "local:\(filename)"
            }
        }


        // MARK: Create Map

        let newMap = MapModel(
            name: cleanedName,
            placeCount: 0,
            routeCount: 0,
            thumbnailName: thumbnailName,
            isPinned: isPinned,
            isFavorite: isFavorite
        )

        modelContext.insert(
            newMap
        )


        // MARK: Save

        do {

            try modelContext.save()

            print(
                "=============================="
            )

            print(
                "✅ MAP CREATED"
            )

            print(
                "=============================="
            )

            print(
                "🗺️ Name: \(newMap.name)"
            )

            print(
                "🖼️ Thumbnail: \(newMap.thumbnailName)"
            )

            print(
                "📍 Places: \(newMap.placeCount)"
            )

            print(
                "🛣️ Routes: \(newMap.routeCount)"
            )

            print(
                "📌 Pinned: \(newMap.isPinned)"
            )

            print(
                "❤️ Favorite: \(newMap.isFavorite)"
            )

            print(
                "=============================="
            )

            dismiss()

        } catch {

            print(
                "=============================="
            )

            print(
                "❌ FAILED TO CREATE MAP"
            )

            print(
                "Error: \(error)"
            )

            print(
                "=============================="
            )
        }
    }
}


// MARK: - Local Image Storage

enum CreateMapLocalImageStorage {

    private static var documentsDirectory: URL {

        FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0]
    }


    static func save(
        data: Data
    ) -> String? {

        guard let image = UIImage(
            data: data
        ) else {

            print(
                "❌ Could not convert selected photo."
            )

            return nil
        }


        // Convert to JPEG so the saved
        // extension always matches the data.

        guard let jpegData = image.jpegData(
            compressionQuality: 0.85
        ) else {

            print(
                "❌ Could not convert image to JPEG."
            )

            return nil
        }


        let filename =
            "\(UUID().uuidString).jpg"

        let url =
            documentsDirectory
                .appendingPathComponent(
                    filename
                )

        do {

            try jpegData.write(
                to: url,
                options: [.atomic]
            )

            print(
                "✅ Personal thumbnail saved:"
            )

            print(
                url.path
            )

            return filename

        } catch {

            print(
                "❌ Failed to save personal thumbnail:"
            )

            print(error)

            return nil
        }
    }


    static func image(
        for filename: String
    ) -> UIImage? {

        let url =
            documentsDirectory
                .appendingPathComponent(
                    filename
                )

        return UIImage(
            contentsOfFile: url.path
        )
    }
}


// MARK: - Preview

#Preview {

    CreateMapView()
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
