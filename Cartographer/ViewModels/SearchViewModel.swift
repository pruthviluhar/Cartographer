//
//  SearchViewModel.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 30/08/26.
//


import SwiftUI
import MapKit
import Combine

@MainActor
final class SearchViewModel: ObservableObject {

    // MARK: - Search Properties

    @Published var searchText: String = ""
    @Published var searchResults: [MKMapItem] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    // MARK: - Service

    private let searchService: SearchService

    // MARK: - Initializer

    init() {
        self.searchService = SearchService()
    }

    // MARK: - Search Places

    func searchPlaces(
        query: String,
        region: MKCoordinateRegion? = nil
    ) async {

        let trimmedQuery = query.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !trimmedQuery.isEmpty else {
            searchResults = []
            errorMessage = nil
            return
        }

        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {
            searchResults = try await searchService.searchPlaces(
                query: trimmedQuery,
                region: region
            )
        } catch {
            searchResults = []
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Search Nearby

    func searchNearby(
        query: String,
        latitude: Double,
        longitude: Double
    ) async {

        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {
            searchResults = try await searchService.searchNearby(
                query: query,
                latitude: latitude,
                longitude: longitude
            )
        } catch {
            searchResults = []
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Clear Search

    func clearSearch() {
        searchText = ""
        searchResults = []
        errorMessage = nil
    }
}
