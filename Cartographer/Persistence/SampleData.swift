//
//  SampleData.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 05/09/26.
//

import Foundation
import SwiftData

enum SampleData {

    // MARK: - Create Sample Maps

    static func maps() -> [MapModel] {

        // ============================================================
        // KEDARNATH
        // ============================================================

        let kedarnath = MapModel(
            name: "Kedarnath Trip",
            thumbnailName: "KedarnathTrip",
            isPinned: true,
            isFavorite: true
        )

        let kedarnathTemple = PlaceModel(
            name: "Kedarnath Temple",
            category: "Temple",
            notes: "One of the most beautiful and important temples in Kedarnath.",
            latitude: 30.7352,
            longitude: 79.0669,
            map: kedarnath
        )

        let kedarnathMarket = PlaceModel(
            name: "Kedarnath Market",
            category: "Shopping",
            notes: "Local shops and stores around Kedarnath.",
            latitude: 30.7345,
            longitude: 79.0662,
            map: kedarnath
        )

        let kedarnathValley = PlaceModel(
            name: "Kedarnath Valley",
            category: "Nature",
            notes: "Beautiful Himalayan mountain scenery and valley views.",
            latitude: 30.7365,
            longitude: 79.0650,
            map: kedarnath
        )

        kedarnath.places = [
            kedarnathTemple,
            kedarnathMarket,
            kedarnathValley
        ]

        kedarnath.placeCount = kedarnath.places.count


        // MARK: Kedarnath Route

        let kedarnathRoute = RouteModel(
            name: "Kedarnath Walking Route",
            distance: 4.8,
            estimatedTime: 75,
            map: kedarnath
        )

        let kedarnathPoint1 = RoutePointModel(
            latitude: 30.7340,
            longitude: 79.0660,
            order: 0,
            route: kedarnathRoute
        )

        let kedarnathPoint2 = RoutePointModel(
            latitude: 30.7352,
            longitude: 79.0669,
            order: 1,
            route: kedarnathRoute
        )

        let kedarnathPoint3 = RoutePointModel(
            latitude: 30.7365,
            longitude: 79.0650,
            order: 2,
            route: kedarnathRoute
        )

        kedarnathRoute.points = [
            kedarnathPoint1,
            kedarnathPoint2,
            kedarnathPoint3
        ]

        kedarnath.routes = [
            kedarnathRoute
        ]

        kedarnath.routeCount = kedarnath.routes.count


        // ============================================================
        // COFFEE SHOPS
        // ============================================================

        let coffeeShops = MapModel(
            name: "Coffee Shops",
            thumbnailName: "CoffeeShops"
        )

        let coffeeHouse = PlaceModel(
            name: "Coffee House",
            category: "Coffee",
            notes: "Good coffee and a comfortable workspace.",
            latitude: 23.0340,
            longitude: 72.5850,
            map: coffeeShops
        )

        let urbanCoffee = PlaceModel(
            name: "Urban Coffee",
            category: "Coffee",
            notes: "Modern cafe with great coffee.",
            latitude: 23.0360,
            longitude: 72.5870,
            map: coffeeShops
        )

        coffeeShops.places = [
            coffeeHouse,
            urbanCoffee
        ]

        coffeeShops.placeCount = coffeeShops.places.count


        // ============================================================
        // DREAM DESTINATIONS
        // ============================================================

        let dreamDestinations = MapModel(
            name: "Dream Destinations",
            thumbnailName: "DreamDestinations"
        )

        let manali = PlaceModel(
            name: "Manali",
            category: "Travel",
            notes: "Beautiful Himalayan destination.",
            latitude: 32.2432,
            longitude: 77.1892,
            map: dreamDestinations
        )

        let goa = PlaceModel(
            name: "Goa",
            category: "Travel",
            notes: "Beautiful beach destination.",
            latitude: 15.2993,
            longitude: 74.1240,
            map: dreamDestinations
        )

        dreamDestinations.places = [
            manali,
            goa
        ]

        dreamDestinations.placeCount =
            dreamDestinations.places.count


        // ============================================================
        // WEEKEND HIKES
        // ============================================================

        let weekendHikes = MapModel(
            name: "Weekend Hikes",
            thumbnailName: "WeekendHikes"
        )

        let mountainTrail = PlaceModel(
            name: "Mountain Trail",
            category: "Nature",
            notes: "Beautiful weekend hiking trail.",
            latitude: 23.0500,
            longitude: 72.6000,
            map: weekendHikes
        )

        let mountainViewpoint = PlaceModel(
            name: "Mountain Viewpoint",
            category: "Nature",
            notes: "Great viewpoint for sunrise and sunset.",
            latitude: 23.0550,
            longitude: 72.6050,
            map: weekendHikes
        )

        weekendHikes.places = [
            mountainTrail,
            mountainViewpoint
        ]

        weekendHikes.placeCount =
            weekendHikes.places.count


        // ============================================================
        // WORK LOCATIONS
        // ============================================================

        let workLocations = MapModel(
            name: "Work Locations",
            thumbnailName: "WorkLocations"
        )

        let mainOffice = PlaceModel(
            name: "Main Office",
            category: "Work",
            notes: "Primary work location.",
            latitude: 23.0400,
            longitude: 72.5900,
            map: workLocations
        )

        workLocations.places = [
            mainOffice
        ]

        workLocations.placeCount =
            workLocations.places.count


        // ============================================================
        // RETURN ALL MAPS
        // ============================================================

        return [
            kedarnath,
            coffeeShops,
            dreamDestinations,
            weekendHikes,
            workLocations
        ]
    }
}
