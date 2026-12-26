//
//  MapViewModel.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 30/08/26.
//


import SwiftUI
import MapKit
import CoreLocation
import Combine

@MainActor
final class MapViewModel: ObservableObject {

    // MARK: - Map Camera

    @Published var cameraPosition: MapCameraPosition = .automatic

    // MARK: - Selected Location

    @Published var selectedCoordinate: CLLocationCoordinate2D?

    // MARK: - Map Style

    enum DisplayStyle: String, CaseIterable, Identifiable {
        case standard = "Standard"
        case satellite = "Satellite"
        case hybrid = "Hybrid"

        var id: String { rawValue }

        var mapStyle: MapStyle {
            switch self {
            case .standard:
                return .standard
            case .satellite:
                return .imagery
            case .hybrid:
                return .hybrid
            }
        }
    }

    @Published var selectedStyle: DisplayStyle = .standard

    // MARK: - Map Controls

    func selectStyle(_ style: DisplayStyle) {
        selectedStyle = style
    }

    // MARK: - Move Camera

    func moveTo(
        coordinate: CLLocationCoordinate2D,
        distance: CLLocationDistance = 2_000
    ) {
        cameraPosition = .region(
            MKCoordinateRegion(
                center: coordinate,
                latitudinalMeters: distance,
                longitudinalMeters: distance
            )
        )
    }

    // MARK: - Select Location

    func selectLocation(
        coordinate: CLLocationCoordinate2D
    ) {
        selectedCoordinate = coordinate
    }

    // MARK: - Clear Selection

    func clearSelection() {
        selectedCoordinate = nil
    }

    // MARK: - Reset Camera

    func resetCamera() {
        cameraPosition = .automatic
        selectedCoordinate = nil
    }
}
