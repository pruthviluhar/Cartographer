//
//  RecentItemsManager.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 24/09/26.
//

import Foundation
import Combine

@MainActor
final class RecentItemsManager: ObservableObject {

    static let shared = RecentItemsManager()

    // MARK: - Types

    enum ItemType: String, Codable {
        case map
        case place
    }

    struct RecentItem: Identifiable, Codable, Equatable {

        let id: UUID
        let type: ItemType
        let viewedAt: Date

        var uniqueID: String {
            "\(type.rawValue)-\(id.uuidString)"
        }
    }

    // MARK: - Published State

    @Published private(set) var items: [RecentItem] = []

    // MARK: - Configuration

    private var storageKey = "Cartographer.Preview"

    func selectAccount(_ key: String) {
        storageKey = "Cartographer.RecentItems." + key
        items = []
        load()
    }

    private let maximumItems = 10

    // MARK: - Init

    private init() {

        load()
    }

    // MARK: - Record Map

    func recordMap(
        _ map: MapModel
    ) {

        record(
            id: map.id,
            type: .map
        )
    }

    func recordMapID(
        _ id: UUID
    ) {

        record(
            id: id,
            type: .map
        )
    }

    // MARK: - Record Place

    func recordPlace(
        _ place: PlaceModel
    ) {

        record(
            id: place.id,
            type: .place
        )
    }

    func recordPlaceID(
        _ id: UUID
    ) {

        record(
            id: id,
            type: .place
        )
    }

    // MARK: - Record

    private func record(
        id: UUID,
        type: ItemType
    ) {

        items.removeAll {

            $0.id == id &&
            $0.type == type
        }

        let item = RecentItem(
            id: id,
            type: type,
            viewedAt: Date()
        )

        items.insert(
            item,
            at: 0
        )

        if items.count > maximumItems {

            items = Array(
                items.prefix(
                    maximumItems
                )
            )
        }

        save()
    }

    // MARK: - Remove

    func remove(
        _ item: RecentItem
    ) {

        items.removeAll {
            $0 == item
        }

        save()
    }

    func removeMap(
        _ id: UUID
    ) {

        items.removeAll {

            $0.id == id &&
            $0.type == .map
        }

        save()
    }

    func removePlace(
        _ id: UUID
    ) {

        items.removeAll {

            $0.id == id &&
            $0.type == .place
        }

        save()
    }

    // MARK: - Clear

    func clearAll() {

        items.removeAll()

        save()
    }

    // MARK: - Persistence

    private func save() {

        do {

            let data = try JSONEncoder().encode(
                items
            )

            UserDefaults.standard.set(
                data,
                forKey: storageKey
            )

        } catch {

            print(
                "❌ Failed to save recent items: \(error)"
            )
        }
    }

    private func load() {

        guard let data =
            UserDefaults.standard.data(
                forKey: storageKey
            )
        else {
            return
        }

        do {

            let decoded =
                try JSONDecoder().decode(
                    [RecentItem].self,
                    from: data
                )

            items = Array(
                decoded.prefix(
                    maximumItems
                )
            )

        } catch {

            print(
                "❌ Failed to load recent items: \(error)"
            )

            items = []
        }
    }
}
