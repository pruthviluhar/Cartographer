import SwiftUI
import SwiftData
import PhotosUI
import MapKit

struct PinDraft {
    static let icons = "mappin star.fill heart.fill house.fill briefcase.fill fork.knife cup.and.saucer.fill bed.double.fill leaf.fill tree.fill mountain.2.fill tent.fill camera.fill cart.fill bag.fill airplane car.fill bus.fill tram.fill bicycle figure.walk pawprint.fill book.fill building.columns.fill cross.case.fill fuelpump.fill parkingsign.circle.fill music.note flag.fill water.waves".components(separatedBy: " ")
    static let colors: [(String, UIColor)] = [
        ("Blue", .systemBlue), ("Purple", .systemPurple), ("Pink", .systemPink),
        ("Red", .systemRed), ("Orange", .systemOrange), ("Green", .systemGreen),
        ("Teal", .systemTeal), ("Indigo", .systemIndigo)
    ]
    static func color(_ name: String) -> UIColor {
        colors.first { $0.0 == name }?.1 ?? .systemBlue
    }
    var symbol: String
    var tint: String
    var photo: Data?
    var loading = false

    init(_ place: PlaceModel? = nil) {
        symbol = place?.symbol ?? "mappin"
        tint = place?.tintName ?? "Blue"
        photo = place?.photo
    }

    func apply(to place: PlaceModel) {
        place.symbol = symbol
        place.tintName = tint
        place.photo = photo
    }
}

struct PinEditor: View {
    @Binding var draft: PinDraft
    @State private var selection: PhotosPickerItem?
    @State private var failed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Pin appearance", systemImage: draft.symbol).font(.headline)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 42))]) {
                ForEach(PinDraft.icons, id: \.self) { icon in
                    Button { draft.symbol = icon } label: {
                        Image(systemName: icon).frame(width: 42, height: 42)
                            .foregroundStyle(draft.symbol == icon ? Color.white : Color.primary)
                            .background(draft.symbol == icon ? Color(uiColor: PinDraft.color(draft.tint)) : Color.secondary.opacity(0.1), in: Circle())
                    }
                    .accessibilityLabel(icon).accessibilityAddTraits(icon == draft.symbol ? .isSelected : [])
                }
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 36))]) {
                ForEach(PinDraft.colors, id: \.0) { name, color in
                    Button { draft.tint = name } label: {
                        Circle().fill(Color(uiColor: color)).frame(width: 34, height: 34)
                            .overlay { if draft.tint == name { Image(systemName: "checkmark").foregroundStyle(.white) } }
                    }.accessibilityLabel(name).accessibilityAddTraits(name == draft.tint ? .isSelected : [])
                }
            }
            if let data = draft.photo, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFit().frame(maxHeight: 200).clipShape(.rect(cornerRadius: 14))
            }
            HStack {
                PhotosPicker(selection: $selection, matching: .images) {
                    Label(draft.photo == nil ? "Attach photo" : "Replace photo", systemImage: "photo")
                }
                if draft.loading { ProgressView() }
                if draft.photo != nil {
                    Spacer()
                    Button("Remove", role: .destructive) { selection = nil; draft.photo = nil; draft.loading = false }
                }
            }
            if failed { Text("Couldn’t load this photo. Please choose another.").foregroundStyle(.red) }
        }
        .task(id: selection) {
            guard let selection else { return }
            draft.loading = true
            failed = false
            defer { if !Task.isCancelled { draft.loading = false } }
            guard let data = try? await selection.loadTransferable(type: Data.self),
                  let image = UIImage(data: data),
                  let preview = await image.byPreparingThumbnail(ofSize: CGSize(width: 1600, height: 1600)),
                  let jpeg = preview.jpegData(compressionQuality: 0.82)
            else { if !Task.isCancelled { failed = true }; return }
            if !Task.isCancelled { draft.photo = jpeg }
        }
    }
}

struct PlaceExtras: View {
    let place: PlaceModel
    @Environment(\.modelContext) private var context
    var body: some View {
        let location = CLLocation(latitude: place.latitude, longitude: place.longitude)
        VStack(alignment: .leading, spacing: 12) {
            Label(place.address ?? "\(place.latitude.formatted()), \(place.longitude.formatted())", systemImage: "mappin.and.ellipse")
                .textSelection(.enabled)
            if let data = place.photo, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFit().clipShape(.rect(cornerRadius: 16))
            }
            if let link = URL(string: "https://maps.apple.com/?ll=\(place.latitude),\(place.longitude)") {
                ShareLink("Share location", item: link)
            }
        }
        .task(id: [place.latitude, place.longitude]) {
            guard place.address == nil, let request = MKReverseGeocodingRequest(location: location),
                  let item = try? await request.mapItems.first, !Task.isCancelled,
                  place.modelContext != nil else { return }
            place.address = item.address?.fullAddress ?? item.name
            try? context.save()
        }
    }
}
