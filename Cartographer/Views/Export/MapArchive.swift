import SwiftUI
import SwiftData
import UniformTypeIdentifiers
import CoreLocation
import ImageIO

struct MapArchive: Codable {
    struct Pin: Codable {
        let name, category, notes, symbol, tint: String
        let address: String?
        let photo: Data?
        let latitude, longitude: Double
        let favorite: Bool
    }
    struct Path: Codable {
        let name: String
        let points: [Point]
    }
    struct Point: Codable {
        let latitude, longitude: Double
        var location: CLLocation { CLLocation(latitude: latitude, longitude: longitude) }
        var valid: Bool { CLLocationCoordinate2DIsValid(location.coordinate) }
    }
    let version: Int
    let name: String
    let pins: [Pin]
    let paths: [Path]
    let cover: Data?
    static let limit = 40 * 1024 * 1024

    init(_ map: MapModel) {
        version = 1
        name = map.name
        if let url = map.localThumbnail {
            cover = try? Data(contentsOf: url)
        } else {
            cover = map.thumbnailName.isEmpty ? nil : UIImage(named: map.thumbnailName)?.jpegData(compressionQuality: 0.8)
        }
        pins = map.places.map {
            Pin(name: $0.name, category: $0.category, notes: $0.notes, symbol: $0.symbol,
                tint: $0.tintName, address: $0.address, photo: $0.photo,
                latitude: $0.latitude, longitude: $0.longitude, favorite: $0.isFavorite)
        }
        paths = map.routes.map { route in
            Path(name: route.name, points: route.points.sorted { $0.order < $1.order }.map {
                Point(latitude: $0.latitude, longitude: $0.longitude)
            })
        }
    }

    func validate() throws {
        func validImage(_ data: Data?) -> Bool {
            guard let data else { return true }
            guard let source = CGImageSourceCreateWithData(data as CFData, nil),
                  let info = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
                  let w = info[kCGImagePropertyPixelWidth] as? Int,
                  let h = info[kCGImagePropertyPixelHeight] as? Int else { return false }
            return (1...12000).contains(w) && (1...12000).contains(h) && w * h <= 50000000
        }
        guard version == 1, !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              validImage(cover), pins.count <= 5000, paths.count <= 500,
              paths.reduce(0, { $0 + $1.points.count }) <= 10000,
              pins.allSatisfy({ !$0.name.isEmpty && PinDraft.icons.contains($0.symbol)
                  && Point(latitude: $0.latitude, longitude: $0.longitude).valid && validImage($0.photo) }),
              paths.allSatisfy({ !$0.name.isEmpty && $0.points.count >= 2 && $0.points.allSatisfy(\.valid) })
        else { throw CocoaError(.fileReadCorruptFile) }
    }

    func insert(into context: ModelContext) throws {
        try validate()
        let map = MapModel(name: name, placeCount: pins.count, routeCount: paths.count)
        if let cover {
            guard let filename = CreateMapLocalImageStorage.save(data: cover) else { throw CocoaError(.fileWriteUnknown) }
            map.thumbnailName = "local:" + filename
        }
        let file = map.localThumbnail
        context.insert(map)
        for pin in pins {
            let place = PlaceModel(name: pin.name, category: pin.category, notes: pin.notes, latitude: pin.latitude,
                                   longitude: pin.longitude, isFavorite: pin.favorite, map: map)
            place.symbol = pin.symbol
            place.tintName = pin.tint
            place.photo = pin.photo
            place.address = pin.address
            context.insert(place)
        }
        for path in paths {
            let distance = zip(path.points, path.points.dropFirst()).reduce(0.0) {
                $0 + $1.0.location.distance(from: $1.1.location)
            }
            let route = RouteModel(name: path.name, distance: distance, estimatedTime: distance / 1.4, map: map)
            context.insert(route)
            for (order, point) in path.points.enumerated() {
                context.insert(RoutePointModel(latitude: point.latitude, longitude: point.longitude, order: order, route: route))
            }
        }
        do { try context.saveReporting(.imported(map.name)) }
        catch {
            context.rollback()
            if let file { try? FileManager.default.removeItem(at: file) }
            throw error
        }
    }
}

struct ImportMapButton: View {
    @Environment(\.modelContext) private var context
    @State private var picking = false
    @State private var message: String?
    var body: some View {
        Button { picking = true } label: { Label("Import map", systemImage: "square.and.arrow.down") }
            .fileImporter(isPresented: $picking, allowedContentTypes: [.item]) { result in
                do {
                    let url = try result.get()
                    let scoped = url.startAccessingSecurityScopedResource()
                    defer { if scoped { url.stopAccessingSecurityScopedResource() } }
                    guard url.pathExtension.lowercased() == "cartographer",
                          let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize,
                          size <= MapArchive.limit else { throw CocoaError(.fileReadCorruptFile) }
                    let handle = try FileHandle(forReadingFrom: url)
                    defer { try? handle.close() }
                    guard let data = try handle.read(upToCount: MapArchive.limit + 1),
                          data.count <= MapArchive.limit else { throw CocoaError(.fileReadCorruptFile) }
                    let archive = try JSONDecoder().decode(MapArchive.self, from: data)
                    try archive.insert(into: context)
                    message = "Imported \(archive.name) as a new map."
                } catch {
                    message = "Choose a valid .cartographer file up to 40 MB. \(error.localizedDescription)"
                }
            }
            .alert("Import map", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
                Button("OK") { message = nil }
            } message: { Text(message ?? "") }
    }
}
