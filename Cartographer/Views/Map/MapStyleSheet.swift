//
//  MapStyleSheet.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 30/08/26.
//

import SwiftUI
import MapKit
import UIKit

struct MapStyleSheet: View {

    // MARK: - Properties

    @Binding var selectedStyle: MapStyleOption

    // MARK: - Environment

    @Environment(\.dismiss)
    private var dismiss

    // MARK: - Body

    var body: some View {

        NavigationStack {

            ScrollView(showsIndicators: false) {

                VStack(
                    alignment: .leading,
                    spacing: 20
                ) {

                    // MARK: Description

                    VStack(
                        alignment: .leading,
                        spacing: 6
                    ) {

                        Text("Choose how your map looks")
                            .font(
                                .system(
                                    size: 15,
                                    weight: .medium
                                )
                            )
                            .foregroundStyle(
                                CartographerTheme.textSecondary
                            )
                    }
                    .padding(.horizontal, 20)

                    // MARK: Map Styles

                    VStack(spacing: 14) {

                        ForEach(
                            MapStyleOption.allCases,
                            id: \.self
                        ) { style in

                            mapStyleRow(style: style)
                        }
                    }
                    .padding(.horizontal, 20)

                    Spacer(minLength: 20)
                }
                .padding(.top, 10)
            }
            .background(
                CartographerTheme.background
                    .ignoresSafeArea()
            )
            .navigationTitle("Map Style")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {

                ToolbarItem(
                    placement: .topBarTrailing
                ) {

                    Button("Done") {
                        dismiss()
                    }
                    .font(
                        .system(
                            size: 16,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.primary
                    )
                }
            }
        }
        .presentationDetents([
            .medium,
            .large
        ])
        .presentationDragIndicator(.visible)
    }
}

// MARK: - Style Row

private extension MapStyleSheet {

    func mapStyleRow(
        style: MapStyleOption
    ) -> some View {

        Button {

            withAnimation(
                .easeInOut(duration: 0.2)
            ) {

                selectedStyle = style
            }

        } label: {

            HStack(spacing: 15) {

                // MARK: Preview

                MapStylePreview(style: style)
                    .frame(
                        width: 125,
                        height: 82
                    )
                    .clipShape(
                        RoundedRectangle(
                            cornerRadius: 14,
                            style: .continuous
                        )
                    )
                    .overlay {

                        RoundedRectangle(
                            cornerRadius: 14,
                            style: .continuous
                        )
                        .stroke(
                            selectedStyle == style
                            ? CartographerTheme.primary
                            : CartographerTheme.divider,
                            lineWidth:
                                selectedStyle == style
                                ? 2
                                : 1
                        )
                    }

                // MARK: Text

                VStack(
                    alignment: .leading,
                    spacing: 5
                ) {

                    Text(style.title)
                        .font(
                            .system(
                                size: 17,
                                weight: .semibold
                            )
                        )
                        .foregroundStyle(
                            CartographerTheme.textPrimary
                        )

                    Text(style.subtitle)
                        .font(
                            .system(
                                size: 12,
                                weight: .regular
                            )
                        )
                        .foregroundStyle(
                            CartographerTheme.textSecondary
                        )
                        .lineLimit(2)

                    Spacer()
                }
                .frame(
                    maxHeight: .infinity,
                    alignment: .top
                )

                Spacer(minLength: 0)

                // MARK: Checkmark

                if selectedStyle == style {

                    Image(
                        systemName:
                            "checkmark.circle.fill"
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
            }
            .padding(12)
            .frame(minHeight: 106)
            .background {

                if selectedStyle == style {

                    CartographerTheme.primary
                        .opacity(0.08)

                } else {

                    CartographerTheme.cardBackground
                }
            }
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
                    selectedStyle == style
                    ? CartographerTheme.primary.opacity(0.45)
                    : CartographerTheme.divider,
                    lineWidth: 1
                )
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Map Style Preview

struct MapStylePreview: View {

    let style: MapStyleOption

    @State private var image: UIImage?

    var body: some View {

        ZStack {

            if let image {

                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()

            } else {

                Rectangle()
                    .fill(
                        CartographerTheme.secondaryBackground
                    )
                    .overlay {

                        ProgressView()
                            .tint(
                                CartographerTheme.primary
                            )
                    }
            }
        }
        .clipped()
        .task(id: style) {

            await loadPreview()
        }
    }

    // MARK: - Generate Snapshot

    @MainActor
    private func loadPreview() async {

        let options = MKMapSnapshotter.Options()

        // Ahmedabad
        // Gives a good mixture of roads,
        // buildings and surrounding areas.

        options.region =
            MKCoordinateRegion(
                center: CLLocationCoordinate2D(
                    latitude: 23.0225,
                    longitude: 72.5714
                ),
                span: MKCoordinateSpan(
                    latitudeDelta: 0.055,
                    longitudeDelta: 0.055
                )
            )

        options.size = CGSize(
            width: 500,
            height: 330
        )

        options.scale = UIScreen.main.scale

        // MARK: Map Type

        switch style {

        case .standard:

            options.mapType = .standard

        case .satellite:

            options.mapType = .satellite

        case .hybrid:

            options.mapType = .hybrid
        }

        let snapshotter =
            MKMapSnapshotter(
                options: options
            )

        do {

            let snapshot =
                try await snapshotter.start()

            image = snapshot.image

        } catch {

            print(
                "❌ Map preview failed: \(error)"
            )
        }
    }
}

// MARK: - Map Style Subtitles

extension MapStyleOption {

    var subtitle: String {

        switch self {

        case .standard:
            return "Clean roads and places"

        case .satellite:
            return "Real-world satellite imagery"

        case .hybrid:
            return "Satellite imagery with roads"
        }
    }
}

// MARK: - Preview

#Preview {

    MapStyleSheet(
        selectedStyle:
            .constant(.standard)
    )
}
