//
//  PlaceViewModel.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 27/11/26.
//



import SwiftUI
import MapKit
import CoreLocation
import Combine

@MainActor
final class PlaceViewModel: ObservableObject {

    // MARK: - Place Details

    @Published var title = ""
    @Published var notes = ""
    @Published var address = ""
    @Published var category = "Place"

    // MARK: - Location

    @Published var coordinate: CLLocationCoordinate2D?

    // MARK: - Loading State

    @Published var isLoadingAddress = false
    @Published var errorMessage: String?

    private let geocodingService = GeocodingService()

    // MARK: - Validation

    var isValid: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        && coordinate != nil
    }

    // MARK: - Reverse Geocoding

    func updateAddress(
        latitude: Double,
        longitude: Double
    ) async {

        isLoadingAddress = true
        errorMessage = nil

        defer {
            isLoadingAddress = false
        }

        let location = CLLocation(
            latitude: latitude,
            longitude: longitude
        )

        coordinate = location.coordinate

        do {
            let placemark = try await geocodingService.reverseGeocode(
                location: location
            )

            address = geocodingService.formattedAddress(
                from: placemark
            )

        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Set Coordinate

    func setCoordinate(
        _ coordinate: CLLocationCoordinate2D
    ) {
        self.coordinate = coordinate
    }

    // MARK: - Clear Form

    func resetForm() {
        title = ""
        notes = ""
        address = ""
        category = "Place"
        coordinate = nil
        errorMessage = nil
    }
}
