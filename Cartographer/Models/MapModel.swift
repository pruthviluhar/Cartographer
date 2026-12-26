//
//  MapModel.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 30/08/26.
//

import Foundation
import SwiftData

@Model
final class MapModel {

    // MARK: - Properties

    var id: UUID
    var name: String
    var placeCount: Int
    var routeCount: Int
    var thumbnailName: String

    var isPinned: Bool
    var isFavorite: Bool

    var createdAt: Date

    // MARK: - Relationships

    @Relationship(
        deleteRule: .cascade,
        inverse: \PlaceModel.map
    )
    var places: [PlaceModel] = []

    @Relationship(
        deleteRule: .cascade,
        inverse: \RouteModel.map
    )
    var routes: [RouteModel] = []

    var localThumbnail: URL? {
        guard thumbnailName.hasPrefix("local:") else { return nil }
        let file = String(thumbnailName.dropFirst(6))
        guard file.hasSuffix(".jpg"), UUID(uuidString: String(file.dropLast(4))) != nil else { return nil }
        return URL.documentsDirectory.appendingPathComponent(file)
    }

    // MARK: - Init

    init(
        name: String,
        placeCount: Int = 0,
        routeCount: Int = 0,
        thumbnailName: String = "",
        isPinned: Bool = false,
        isFavorite: Bool = false
    ) {

        self.id = UUID()
        self.name = name
        self.placeCount = placeCount
        self.routeCount = routeCount
        self.thumbnailName = thumbnailName

        self.isPinned = isPinned
        self.isFavorite = isFavorite

        self.createdAt = Date()
    }
}
