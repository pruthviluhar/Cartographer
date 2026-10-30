//
//  RouteModel.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 02/09/26.
//

import Foundation
import SwiftData

@Model
final class RouteModel {

    // MARK: - Properties

    var id: UUID
    var name: String

    /// Total route distance in meters
    var distance: Double

    /// Estimated travel time in seconds
    var estimatedTime: Double

    var createdAt: Date

    // MARK: - Relationship

    var map: MapModel?

    @Relationship(
        deleteRule: .cascade,
        inverse: \RoutePointModel.route
    )
    var points: [RoutePointModel] = []

    // MARK: - Init

    init(
        name: String,
        distance: Double = 0,
        estimatedTime: Double = 0,
        map: MapModel? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.distance = distance
        self.estimatedTime = estimatedTime
        self.createdAt = Date()
        self.map = map
    }
}
