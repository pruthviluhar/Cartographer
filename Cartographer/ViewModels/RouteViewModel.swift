//
//  RouteViewModel.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 30/08/26.
//


import SwiftUI
import MapKit
import CoreLocation
import Combine

@MainActor
final class RouteViewModel: ObservableObject {

    // MARK: - Route Locations

    @Published var startCoordinate: CLLocationCoordinate2D?
    @Published var destinationCoordinate: CLLocationCoordinate2D?

    // MARK: - Transport Type

    enum TransportType: String, CaseIterable, Identifiable {
        case walking = "Walking"
        case driving = "Driving"
        case transit = "Transit"

        var id: String { rawValue }

        var mapKitType: MKDirectionsTransportType {
            switch self {
            case .walking:
                return .walking
            case .driving:
                return .automobile
            case .transit:
                return .transit
            }
        }
    }

    @Published var selectedTransport: TransportType = .driving

    // MARK: - Route Result

    @Published var routeResult: RouteCalculationResult?
    @Published var isCalculating = false
    @Published var errorMessage: String?

    private let directionsService = DirectionsService()

    // MARK: - Validation

    var canCalculateRoute: Bool {
        startCoordinate != nil && destinationCoordinate != nil
    }

    // MARK: - Set Locations

    func setStartLocation(_ coordinate: CLLocationCoordinate2D) {
        startCoordinate = coordinate
        routeResult = nil
        errorMessage = nil
    }

    func setDestination(_ coordinate: CLLocationCoordinate2D) {
        destinationCoordinate = coordinate
        routeResult = nil
        errorMessage = nil
    }

    // MARK: - Calculate Route

    func calculateRoute() async {

        guard
            let start = startCoordinate,
            let destination = destinationCoordinate
        else {
            errorMessage = "Please select a starting point and destination."
            return
        }

        isCalculating = true
        errorMessage = nil
        routeResult = nil

        defer {
            isCalculating = false
        }

        do {
            routeResult = try await directionsService.calculateRoute(
                through: [start, destination],
                transportType: selectedTransport.mapKitType
            )
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Swap Locations

    func swapLocations() {
        let previousStart = startCoordinate

        startCoordinate = destinationCoordinate
        destinationCoordinate = previousStart

        routeResult = nil
        errorMessage = nil
    }

    // MARK: - Clear Route

    func clearRoute() {
        startCoordinate = nil
        destinationCoordinate = nil
        routeResult = nil
        errorMessage = nil
    }
}
