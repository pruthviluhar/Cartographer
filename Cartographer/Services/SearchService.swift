//
//  SearchService.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 30/08/26.
//

import Foundation
import MapKit
import CoreLocation

// MARK: - Search Service

final class SearchService {

    enum SearchError: LocalizedError {
        case emptyQuery
        case noResults

        var errorDescription: String? {
            switch self {
            case .emptyQuery:
                return "Please enter a place to search."
            case .noResults:
                return "No matching places were found."
            }
        }
    }

    // MARK: - Search Places

    func searchPlaces(
        query: String,
        region: MKCoordinateRegion? = nil,
        resultLimit: Int = 15
    ) async throws -> [MKMapItem] {

        let searchText = query.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !searchText.isEmpty else {
            throw SearchError.emptyQuery
        }

        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = searchText

        if let region {
            request.region = region
        }

        let search = MKLocalSearch(request: request)
        let response = try await search.start()

        let results = Array(response.mapItems.prefix(
            max(1, resultLimit)
        ))

        guard !results.isEmpty else {
            throw SearchError.noResults
        }

        return results
    }

    // MARK: - Search Near Coordinates

    func searchNearby(
        query: String,
        latitude: Double,
        longitude: Double,
        radius: CLLocationDistance = 5_000,
        resultLimit: Int = 15
    ) async throws -> [MKMapItem] {

        let center = CLLocationCoordinate2D(
            latitude: latitude,
            longitude: longitude
        )

        let region = MKCoordinateRegion(
            center: center,
            latitudinalMeters: radius * 2,
            longitudinalMeters: radius * 2
        )

        return try await searchPlaces(
            query: query,
            region: region,
            resultLimit: resultLimit
        )
    }
}
