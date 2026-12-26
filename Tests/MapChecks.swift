import SwiftData
import UIKit
import MapKit

@main
struct MapChecks {
    @MainActor static func main() async throws {
        let schema = Schema([MapModel.self, PlaceModel.self, RouteModel.self, RoutePointModel.self])
        func store() throws -> ModelContainer {
            try ModelContainer(for: schema, configurations: [ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)])
        }
        let first = try store()
        let folder = URL.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        func diskStore(_ account: String) throws -> ModelContainer {
            let config = ModelConfiguration(account, schema: schema, url: folder.appendingPathComponent(account + ".store"), cloudKitDatabase: .none)
            return try ModelContainer(for: schema, configurations: [config])
        }
        let second = try diskStore("accountB")
        let context = first.mainContext
        let map = MapModel(name: "Weekend")
        context.insert(map)
        let pin = PlaceModel(name: "Cafe", category: "Coffee", notes: "Try espresso", latitude: 37.7,
                             longitude: -122.4, isFavorite: true, map: map)
        pin.address = "Saved address"
        pin.symbol = "cup.and.saucer.fill"
        pin.tintName = "Green"
        pin.photo = UIGraphicsImageRenderer(size: CGSize(width: 16, height: 16)).image { ctx in
            UIColor.red.setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: 16, height: 16))
        }.jpegData(compressionQuality: 0.8)
        context.insert(pin)
        let route = RouteModel(name: "Walk", map: map)
        context.insert(route)
        for index in [2, 0, 1] {
            context.insert(RoutePointModel(latitude: 37.7 + Double(index) / 100, longitude: -122.4, order: index, route: route))
        }
        try context.save()
        let extra = RouteModel(name: "Walk", map: map)
        context.insert(extra)
        context.insert(RoutePointModel(latitude: 38, longitude: -122, order: 0, route: extra))
        map.routeCount = 2
        try context.save()
        try context.deleteRouteReporting(extra)
        let remainingPoints = try context.fetchCount(FetchDescriptor<RoutePointModel>())
        precondition(map.routeCount == 1 && map.routes.map(\.id) == [route.id])
        precondition(remainingPoints == 3 && map.places.count == 1)
        print("PASS: deleting a route removes only its points and preserves the other route and places")
        let destination = second.mainContext
        let before = try destination.fetchCount(FetchDescriptor<MapModel>())
        precondition(before == 0)
        let data = try JSONEncoder().encode(MapArchive(map))
        let archive = try JSONDecoder().decode(MapArchive.self, from: data)
        try archive.insert(into: destination)
        let other = try diskStore("accountC")
        let otherCount = try other.mainContext.fetchCount(FetchDescriptor<MapModel>())
        precondition(otherCount == 0)
        let reopened = try diskStore("accountB")
        let verify = ModelContext(reopened)
        let copy = try verify.fetch(FetchDescriptor<MapModel>()).first!
        precondition(copy.name == map.name && copy.id != map.id && copy.places.count == 1 && copy.routes.count == 1)
        let saved = copy.places[0]
        precondition(saved.isFavorite && saved.address == pin.address && saved.symbol == pin.symbol && saved.tintName == pin.tintName)
        precondition(saved.notes == pin.notes && saved.photo != nil && saved.photo == pin.photo)
        precondition(copy.routes[0].points.count == 3 && copy.routes[0].distance > 2000)
        precondition(archive.paths[0].points.map(\.latitude) == [0, 1, 2].map { 37.7 + Double($0) / 100 })
        precondition(PinDraft.icons.count == 30 && PinDraft.icons.allSatisfy { UIImage(systemName: $0) != nil })
        var json = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        var pins = json["pins"] as! [[String: Any]]
        pins[0]["latitude"] = 120
        json["pins"] = pins
        let invalid = try JSONDecoder().decode(MapArchive.self, from: JSONSerialization.data(withJSONObject: json))
        do { try invalid.insert(into: verify); fatalError("Invalid coordinates accepted") } catch {}
        let deletion = LibraryChange.deleted(.map, copy.name)
        verify.delete(copy)
        try verify.saveReporting(deletion)
        precondition(deletion.message.title == "Map Deleted")
        precondition(deletion.message.body.contains("Weekend"))
        precondition(LibraryChange.deleted(.place, "Lake").message.title == "Place Deleted")
        precondition(LibraryChange.deleted(.route, "Trail").message.title == "Route Deleted")
        precondition(LibraryChange.pinned("Weekend", false).message.title == "Map Unpinned")
        precondition(LibraryChange.favorite(.map, "Weekend", true).message.body.contains("Weekend"))
        let events: [LibraryChange] = [
            .created(.map, "A"), .deleted(.map, "A"), .imported("A"),
            .pinned("A", true), .pinned("A", false),
            .favorite(.map, "A", true), .favorite(.map, "A", false),
            .created(.place, "A"), .updated(.place, "A"), .deleted(.place, "A"),
            .favorite(.place, "A", true), .favorite(.place, "A", false),
            .created(.route, "A"), .updated(.route, "A"), .deleted(.route, "A"), .cleared
        ]
        precondition(Set(events.map { $0.topic.key }).count == events.count)
        precondition(LibraryChange.created(.map, "B").topic == events[0].topic)
        print("PASS: action-specific alert content and independent preference keys")
        let counts = try [verify.fetchCount(FetchDescriptor<MapModel>()), verify.fetchCount(FetchDescriptor<PlaceModel>()),
                          verify.fetchCount(FetchDescriptor<RouteModel>()), verify.fetchCount(FetchDescriptor<RoutePointModel>())]
        precondition(counts == [0, 0, 0, 0])
        do { _ = try await DirectionsService().calculateRoute(through: []); fatalError("Missing points accepted") }
        catch DirectionsService.DirectionsError.insufficientCoordinates {}
        if CommandLine.arguments.contains("--live") { try await liveChecks() }
        print("PASS: disk reopen, independent stores, archive round trip, photo, symbols, waypoint order, input validation, cascade deletion, route guard")
    }
}

extension MapChecks {
    @MainActor static func liveChecks() async throws {
        let coordinates = [
            CLLocationCoordinate2D(latitude: 37.78, longitude: -122.42),
            CLLocationCoordinate2D(latitude: 37.785, longitude: -122.41),
            CLLocationCoordinate2D(latitude: 37.79, longitude: -122.42)
        ]
        let service = DirectionsService()
        for mode in [MKDirectionsTransportType.walking, .automobile] {
            let result = try await service.calculateRoute(through: coordinates, transportType: mode)
            precondition(result.routes.count == 2 && result.expectedTravelTime > 0 && result.totalDistance > 0)
            precondition(result.routes.allSatisfy { !$0.steps.isEmpty })
            print("PASS directions", mode.rawValue, result.distanceText, result.travelTimeText)
        }
        let address = try await GeocodingService().reverseGeocode(latitude: 37.78, longitude: -122.42)
        precondition(address.address?.fullAddress != nil)
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = "Ferry Building San Francisco"
        let response = try await MKLocalSearch(request: request).start()
        precondition(!response.mapItems.isEmpty)
        print("PASS: reverse geocoding and search")
    }
}
