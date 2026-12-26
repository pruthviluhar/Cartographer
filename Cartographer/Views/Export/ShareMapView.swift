import SwiftUI
import MapKit

struct ShareMapView: View {
    let map: MapModel
    let region: MKCoordinateRegion
    let size: CGSize
    let style: MapStyleOption
    let routes: [RouteModel]
    var camera: MKMapCamera? = nil
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme
    @State private var image: UIImage?
    @State private var error: String?
    @State private var retry = 0
    @State private var activity: SharePayload?
    @State private var fileError = false

    var body: some View {
        NavigationStack {
            List {
                Section("Visible map") {
                    if let image {
                        Image(uiImage: image).resizable().scaledToFit().frame(maxHeight: 300).frame(maxWidth: .infinity)
                        Button("Share image", systemImage: "photo") { activity = SharePayload(item: image) }
                    } else if let error {
                        Text(error)
                        Button("Retry") { retry += 1 }
                    } else { ProgressView("Rendering map…") }
                    if let link = URL(string: "https://maps.apple.com/?ll=\(region.center.latitude),\(region.center.longitude)&spn=\(region.span.latitudeDelta),\(region.span.longitudeDelta)") {
                        ShareLink("Share map center in Apple Maps", item: link)
                    }
                }
                Section {
                    Button("Share .cartographer file", systemImage: "doc") {
                        do {
                            let archive = MapArchive(map)
                            try archive.validate()
                            let data = try JSONEncoder().encode(archive)
                            guard data.count <= MapArchive.limit else { throw CocoaError(.fileWriteOutOfSpace) }
                            let url = URL.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".cartographer")
                            try data.write(to: url, options: .atomic)
                            activity = SharePayload(item: url)
                        } catch { fileError = true }
                    }
                } footer: {
                    Text("Includes every pin, note, address, photo and route, even outside the current view. Import from the Maps tab. Maximum file size is 40 MB.")
                }
            }
            .navigationTitle("Share map")
            .toolbar { Button("Done") { dismiss() } }
            .sheet(item: $activity) { payload in
                ActivitySheet(payload: payload).onDisappear {
                    if let url = payload.item as? URL { try? FileManager.default.removeItem(at: url) }
                }
            }
            .alert("Cannot create map file. Check available storage and map size.", isPresented: $fileError) {}
            .task(id: retry) {
                error = nil
                do {
                    image = try await MapSnapshotService.render(region: region, size: size, style: style, camera: camera,
                        dark: scheme == .dark, pins: map.places.map { MapPin($0) }, paths: routes.map { MapPath($0) })
                } catch { self.error = error.localizedDescription }
            }
        }
    }
}

private struct SharePayload: Identifiable {
    let id = UUID()
    let item: Any
}

private struct ActivitySheet: UIViewControllerRepresentable {
    let payload: SharePayload
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [payload.item], applicationActivities: nil)
    }
    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
