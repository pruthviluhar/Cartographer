//
//  RoutePointModel.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 02/09/26.
//

import Foundation
import SwiftData

@Model
final class RoutePointModel {

    // MARK: - Properties

    var id: UUID

    var latitude: Double
    var longitude: Double

    /// Position of this point in the route
    var order: Int

    var createdAt: Date

    // MARK: - Relationship

    var route: RouteModel?

    // MARK: - Init

    init(
        latitude: Double,
        longitude: Double,
        order: Int,
        route: RouteModel? = nil
    ) {
        self.id = UUID()
        self.latitude = latitude
        self.longitude = longitude
        self.order = order
        self.createdAt = Date()
        self.route = route
    }
}
