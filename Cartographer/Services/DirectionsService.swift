//
//  DirectionsService.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 30/08/26.
//

import Foundation
import MapKit
import CoreLocation

// MARK: - Route Calculation Result

struct RouteCalculationResult {
    let routes: [MKRoute]
    let totalDistance: CLLocationDistance
    let expectedTravelTime: TimeInterval

    var distanceText: String {
        if totalDistance < 1_000 {
            return "\(Int(totalDistance)) m"
        }

        return String(format: "%.2f km", totalDistance / 1_000)
    }

    var travelTimeText: String {
        let minutes = Int(expectedTravelTime / 60)

        if minutes < 60 {
            return "\(minutes) min"
        }

        let hours = minutes / 60
        let remainingMinutes = minutes % 60

        return remainingMinutes == 0
            ? "\(hours) hr"
            : "\(hours) hr \(remainingMinutes) min"
    }
}

// MARK: - Directions Service

final class DirectionsService {

    enum DirectionsError: LocalizedError {
        case insufficientCoordinates
        case noRouteFound

        var errorDescription: String? {
            switch self {
            case .insufficientCoordinates:
                return "At least two locations are required."
            case .noRouteFound:
                return "No route could be found between these locations."
            }
        }
    }

    // MARK: Calculate Between Two Locations

    func calculateRoute(
        from source: CLLocationCoordinate2D,
        to destination: CLLocationCoordinate2D,
        transportType: MKDirectionsTransportType = .walking
    ) async throws -> MKRoute {

        let request = MKDirections.Request()

        request.source = MKMapItem(
            location: CLLocation(latitude: source.latitude, longitude: source.longitude), address: nil
        )

        request.destination = MKMapItem(
            location: CLLocation(latitude: destination.latitude, longitude: destination.longitude), address: nil
        )

        request.transportType = transportType

        let directions = MKDirections(request: request)

        let response = try await directions.calculate()

        guard let route = response.routes.first else {
            throw DirectionsError.noRouteFound
        }

        return route
    }

    // MARK: Calculate Multiple Waypoints

    func calculateRoute(
        through coordinates: [CLLocationCoordinate2D],
        transportType: MKDirectionsTransportType = .walking
    ) async throws -> RouteCalculationResult {

        guard coordinates.count >= 2 else {
            throw DirectionsError.insufficientCoordinates
        }

        var calculatedRoutes: [MKRoute] = []

        var totalDistance: CLLocationDistance = 0
        var totalTravelTime: TimeInterval = 0

        for index in 0..<(coordinates.count - 1) {

            try Task.checkCancellation()
            let route = try await calculateRoute(
                from: coordinates[index],
                to: coordinates[index + 1],
                transportType: transportType
            )

            calculatedRoutes.append(route)

            totalDistance += route.distance
            totalTravelTime += route.expectedTravelTime
        }

        return RouteCalculationResult(
            routes: calculatedRoutes,
            totalDistance: totalDistance,
            expectedTravelTime: totalTravelTime
        )
    }
}
