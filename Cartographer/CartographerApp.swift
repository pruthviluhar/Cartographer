//
//  CartographerApp.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 24/08/26.
//

import SwiftUI
import CoreData

@main
struct CartographerApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
