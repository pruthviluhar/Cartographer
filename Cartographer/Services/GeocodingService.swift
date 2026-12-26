//
//  GeocodingService.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 30/08/26.
//


import Foundation
import MapKit

// MARK: - Geocoding Service

final class GeocodingService {

    enum GeocodingError: LocalizedError {
        case noResults
        case invalidAddress

        var errorDescription: String? {
            switch self {
            case .noResults:
                return "No location information was found."
            case .invalidAddress:
                return "Please enter a valid address."
            }
        }
    }



    // MARK: - Address to Coordinates

    func geocodeAddress(
        _ address: String
    ) async throws -> MKMapItem {

        let trimmedAddress = address.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !trimmedAddress.isEmpty else {
            throw GeocodingError.invalidAddress
        }

        guard let request = MKGeocodingRequest(addressString: trimmedAddress),
              let placemark = try await request.mapItems.first else {
            throw GeocodingError.noResults
        }

        return placemark
    }

    // MARK: - Coordinates to Address

    func reverseGeocode(
        latitude: Double,
        longitude: Double
    ) async throws -> MKMapItem {

        let location = CLLocation(
            latitude: latitude,
            longitude: longitude
        )

        return try await reverseGeocode(location: location)
    }

    func reverseGeocode(
        location: CLLocation
    ) async throws -> MKMapItem {

        guard let request = MKReverseGeocodingRequest(location: location),
              let placemark = try await request.mapItems.first else {
            throw GeocodingError.noResults
        }

        return placemark
    }

    // MARK: - Format Address

    func formattedAddress(from placemark: MKMapItem) -> String {

        placemark.address?.fullAddress ?? placemark.name ?? ""
    }
}
