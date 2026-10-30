//
//  CartographerModelContainer.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 24/08/26.
//

import SwiftData

enum CartographerModelContainer {

    static let shared: ModelContainer = {

        let schema = Schema([
            MapModel.self,
            PlaceModel.self,
            RouteModel.self,
            RoutePointModel.self
        ])

        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )

        do {

            return try ModelContainer(
                for: schema,
                configurations: [configuration]
            )

        } catch {

            fatalError(
                "Could not create ModelContainer: \(error)"
            )
        }
    }()
}
