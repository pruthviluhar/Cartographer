//
//  RouteLocationManager.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 28/09/26.
//

import Foundation
import CoreLocation
import Combine

@MainActor
final class RouteLocationManager: NSObject, ObservableObject {

    // MARK: - Location Manager

    private let locationManager = CLLocationManager()

    // MARK: - Published State

    @Published
    private(set) var location: CLLocation?

    @Published
    private(set) var authorizationStatus:
        CLAuthorizationStatus = .notDetermined

    @Published
    private(set) var isUpdatingLocation = false

    @Published
    private(set) var locationError: Error?

    // MARK: - Init

    override init() {

        super.init()

        locationManager.delegate = self

        locationManager.desiredAccuracy =
            kCLLocationAccuracyBest

        locationManager.distanceFilter = 5

        locationManager.activityType =
            .fitness

        authorizationStatus =
            locationManager.authorizationStatus
    }

    // MARK: - Start

    func startUpdating() {

        authorizationStatus =
            locationManager.authorizationStatus

        switch authorizationStatus {

        case .authorizedWhenInUse,
             .authorizedAlways:

            locationManager.startUpdatingLocation()

            isUpdatingLocation = true

        case .notDetermined:

            locationManager.requestWhenInUseAuthorization()

        case .denied,
             .restricted:

            isUpdatingLocation = false

        @unknown default:

            isUpdatingLocation = false
        }
    }

    // MARK: - Stop

    func stopUpdating() {

        locationManager.stopUpdatingLocation()

        isUpdatingLocation = false
    }

    // MARK: - Request Permission

    func requestPermission() {

        locationManager.requestWhenInUseAuthorization()
    }
}

// MARK: - CLLocationManagerDelegate

extension RouteLocationManager:
    CLLocationManagerDelegate {

    nonisolated
    func locationManagerDidChangeAuthorization(
        _ manager: CLLocationManager
    ) {

        let status =
            manager.authorizationStatus

        Task { @MainActor in

            self.authorizationStatus = status

            switch status {

            case .authorizedWhenInUse,
                 .authorizedAlways:

                manager.startUpdatingLocation()

                self.isUpdatingLocation = true

            case .denied,
                 .restricted:

                self.isUpdatingLocation = false

            case .notDetermined:

                break

            @unknown default:

                self.isUpdatingLocation = false
            }
        }
    }

    nonisolated
    func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {

        guard
            let newLocation =
                locations.last
        else {
            return
        }

        Task { @MainActor in

            self.location = newLocation
            self.locationError = nil
        }
    }

    nonisolated
    func locationManager(
        _ manager: CLLocationManager,
        didFailWithError error: Error
    ) {

        Task { @MainActor in

            self.locationError = error
        }
    }
}
