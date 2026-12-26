//
//  PlaceModel.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 31/08/26.
//

import Foundation
import SwiftData

@Model
final class PlaceModel {

    var id: UUID
    var name: String
    var category: String
    var notes: String
    var symbol: String = "mappin"
    var tintName: String = "Blue"
    var address: String?
    @Attribute(.externalStorage) var photo: Data?

    var latitude: Double
    var longitude: Double

    var createdAt: Date

    var isFavorite: Bool

    var map: MapModel?

    init(
        name: String,
        category: String,
        notes: String,
        latitude: Double,
        longitude: Double,
        isFavorite: Bool = false,
        map: MapModel? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.category = category
        self.notes = notes
        self.latitude = latitude
        self.longitude = longitude
        self.createdAt = Date()
        self.isFavorite = isFavorite
        self.map = map
    }
}
