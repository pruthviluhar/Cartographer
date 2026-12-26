import SwiftUI
import ImageIO

enum ProfilePhotoStore {
    private static func file(uid: String) -> URL {
        let key = uid.utf8.map { String(format: "%02x", $0) }.joined()
        return URL.applicationSupportDirectory.appending(path: "ProfilePhotos", directoryHint: .isDirectory)
            .appendingPathComponent(key + ".jpg")
    }

    static func read(uid: String) -> Data? {
        try? Data(contentsOf: file(uid: uid))
    }

    static func write(_ photo: Data?, uid: String) throws {
        let url = file(uid: uid)
        if let photo {
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try photo.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        } else if FileManager.default.fileExists(atPath: url.path) {
            try FileManager.default.removeItem(at: url)
        }
    }

    // Decode only a preview, respecting orientation and dropping source metadata.
    nonisolated static func preview(_ data: Data) -> CGImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: 1600
        ]
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    }
}

struct AvatarCrop: Identifiable {
    let id = UUID()
    let image: UIImage
}

struct AvatarCropView: View {
    let source: UIImage
    let onUse: (Data?) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var zoom = 1.0
    @State private var offset = CGSize.zero
    @GestureState private var drag = CGSize.zero

    private func placement(side: CGFloat) -> CGRect {
        let scale = side / min(source.size.width, source.size.height) * zoom
        let w = source.size.width * scale
        let h = source.size.height * scale
        let x = min((w - side) / 2, max((side - w) / 2, (offset.width + drag.width / side) * side))
        let y = min((h - side) / 2, max((side - h) / 2, (offset.height + drag.height / side) * side))
        return CGRect(x: (side - w) / 2 + x, y: (side - h) / 2 + y, width: w, height: h)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                GeometryReader { proxy in
                    let side = min(proxy.size.width, proxy.size.height)
                    let rect = placement(side: side)
                    Image(uiImage: source)
                        .resizable()
                        .frame(width: rect.width, height: rect.height)
                        .position(x: rect.midX, y: rect.midY)
                        .frame(width: side, height: side)
                        .background(.white)
                        .clipShape(Circle())
                        .contentShape(Circle())
                        .gesture(DragGesture().updating($drag) { value, state, _ in
                            state = value.translation
                        }.onEnded { value in
                            let limitX = (rect.width / side - 1) / 2
                            let limitY = (rect.height / side - 1) / 2
                            offset = CGSize(width: min(limitX, max(-limitX, offset.width + value.translation.width / side)),
                                            height: min(limitY, max(-limitY, offset.height + value.translation.height / side)))
                        })
                        .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
                }
                .frame(maxWidth: 420, maxHeight: 420)
                Text("Drag to reposition").foregroundStyle(.secondary)
                HStack {
                    Image(systemName: "minus.magnifyingglass")
                    Slider(value: $zoom, in: 1...4).accessibilityLabel("Zoom")
                    Image(systemName: "plus.magnifyingglass")
                }
            }
            .padding(28)
            .navigationTitle("Move and Scale")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Use Photo") {
                        let format = UIGraphicsImageRendererFormat()
                        format.scale = 1
                        format.opaque = true
                        let image = UIGraphicsImageRenderer(size: CGSize(width: 512, height: 512), format: format).image { context in
                            UIColor.white.setFill()
                            context.fill(CGRect(x: 0, y: 0, width: 512, height: 512))
                            source.draw(in: placement(side: 512))
                        }
                        onUse(image.jpegData(compressionQuality: 0.9))
                        dismiss()
                    }
                }
            }
        }
    }
}
