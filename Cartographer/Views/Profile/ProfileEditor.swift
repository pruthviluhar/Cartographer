import SwiftUI
import UIKit
import PhotosUI

private enum Portraits {
    static let labels = ["Dark hair and beard", "Curly hair", "Round glasses", "Red hair", "Blue beanie",
                         "Pink headscarf", "Fox", "Koala", "Puppy"]
    static let images: [String: UIImage] = {
        guard let sheet = UIImage(named: "Portraits")?.cgImage else { return [:] }
        let edge = min(sheet.width, sheet.height) / 3
        var values: [String: UIImage] = [:]
        for index in labels.indices {
            let tile = CGRect(x: index % 3 * edge, y: index / 3 * edge, width: edge, height: edge)
            if let image = sheet.cropping(to: tile.insetBy(dx: 2, dy: 2)) {
                values["portrait-\(index)"] = UIImage(cgImage: image)
            }
        }
        return values
    }()
}

private struct AvatarGlyph: View {
    static let systemAvatar = "person.crop.circle.fill"
    let value: String

    var body: some View {
        if value == Self.systemAvatar {
            Image(systemName: Self.systemAvatar)
                .foregroundStyle(.white, Color.gray)
                .accessibilityLabel("Default profile picture")
        } else {
            Text(value)
        }
    }
}

struct ProfileAvatar: View {
    let emoji: String
    let photo: Data?
    let size: CGFloat

    var body: some View {
        Group {
            if let image = photo.flatMap({ UIImage(data: $0) }) ?? Portraits.images[emoji] {
                Image(uiImage: image).resizable().scaledToFill()
                    .accessibilityLabel("Profile picture")
            } else {
                AvatarGlyph(value: emoji)
                    .font(.system(size: size * (emoji == AvatarGlyph.systemAvatar ? 0.96 : 0.56)))
            }
        }
        .frame(width: size, height: size)
        .background(CartographerTheme.primary.opacity(0.12))
        .clipShape(Circle())
        .overlay(Circle().stroke(CartographerTheme.primary.opacity(0.22), lineWidth: 1))
    }
}

struct ProfileEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @ObservedObject var auth: AuthenticationViewModel
    @State private var emoji: String
    @State private var name: String
    @State private var bio: String
    @State private var saving = false
    @State private var errorMessage: String?
    @State private var choosingEmoji = false
    @State private var photo: Data?
    @State private var picked: PhotosPickerItem?
    @State private var loading = false
    @State private var crop: AvatarCrop?
    @State private var showEmoji = false
    private let choices = [AvatarGlyph.systemAvatar, "😀", "😊", "😎", "🤩", "🥳", "🤓", "🥰", "🤠", "🧭", "🌍", "🗺️", "📍", "🏔️", "🏕️", "🏝️", "🌵", "🌊", "🌙", "☀️", "🚀", "✈️", "🚲", "📷", "🎒", "🦊", "🐼", "🐯", "🐧"]

    init(auth: AuthenticationViewModel) {
        self.auth = auth
        _emoji = State(initialValue: auth.profileEmoji)
        _photo = State(initialValue: auth.profilePhoto)
        _name = State(initialValue: auth.displayName)
        _bio = State(initialValue: auth.profileBio)
    }

    private var cleanName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var cleanBio: String { bio.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    ProfileAvatar(emoji: emoji, photo: photo, size: 94)
                        .overlay { if loading { ProgressView().padding().background(.regularMaterial, in: Circle()) } }
                        .frame(maxWidth: .infinity)
                        .listRowBackground(Color.clear)
                }
                Section {
                    Picker("Picture style", selection: $showEmoji) {
                        Text("Avatars").tag(false)
                        Text("Emoji").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .listRowSeparator(.hidden)
                    if showEmoji {
                        emojiGrid
                    } else {
                        portraitGrid
                    }
                }
                Section {
                    PhotosPicker(selection: $picked, matching: .images) {
                        HStack {
                            Label(photo == nil ? "Choose Photo" : "Change Photo", systemImage: "photo.on.rectangle")
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.tertiary)
                                .accessibilityHidden(true)
                        }
                        .contentShape(Rectangle())
                    }
                    if photo != nil {
                        Button("Remove Photo", systemImage: "trash", role: .destructive) { photo = nil }
                    }
                }
                aboutFields
            }
            .task(id: picked) {
                guard let picked else { return }
                loading = true
                defer { loading = false; self.picked = nil }
                do {
                    let data = try await picked.loadTransferable(type: Data.self)
                    if !Task.isCancelled { preparePhoto(data) }
                } catch {
                    if !Task.isCancelled { errorMessage = error.localizedDescription }
                }
            }
            .sheet(item: $crop) { item in
                AvatarCropView(source: item.image) { result in
                    if let result { photo = result }
                    else { errorMessage = "Couldn’t prepare this picture." }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .disabled(saving || loading)
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.disabled(saving || loading)
                }
                ToolbarItem(placement: .confirmationAction) {
                    if saving { ProgressView() }
                    else {
                        Button("Save") { save() }.disabled(cleanName.isEmpty || loading || picked != nil)
                    }
                }
            }
            .sheet(isPresented: $choosingEmoji) {
                CustomEmojiPicker { value in
                    photo = nil
                    emoji = value
                    choosingEmoji = false
                }
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
            }
            .interactiveDismissDisabled(saving)
            .alert("Profile Update", isPresented: Binding(
                get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } }
            )) {
                Button("OK") { errorMessage = nil }
            } message: { Text(errorMessage ?? "") }
        }
    }

    private func preparePhoto(_ data: Data?) {
        guard let data, let preview = ProfilePhotoStore.preview(data) else {
            errorMessage = "No usable photo was found. Choose a different picture."
            return
        }
        crop = AvatarCrop(image: UIImage(cgImage: preview))
    }

    private var portraitGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 14) {
            ForEach(Portraits.labels.indices, id: \.self) { index in
                let key = "portrait-\(index)"
                let selected = photo == nil && emoji == key
                Button {
                    photo = nil
                    emoji = key
                } label: {
                    ProfileAvatar(emoji: key, photo: nil, size: 62)
                        .padding(3)
                        .overlay { if selected { Circle().stroke(CartographerTheme.primary, lineWidth: 2) } }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Portraits.labels[index])
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(.bottom, 4)
    }

    private var emojiGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4),
                                 count: typeSize.isAccessibilitySize ? 4 : 5), spacing: 8) {
            ForEach(choices, id: \.self) { choice in
                Button { photo = nil; emoji = choice } label: {
                    AvatarGlyph(value: choice).font(.system(size: 27))
                        .frame(width: 44, height: 44)
                        .background(photo == nil && emoji == choice ? CartographerTheme.primary.opacity(0.12) : Color.clear, in: Circle())
                        .overlay {
                            if photo == nil && emoji == choice { Circle().stroke(CartographerTheme.primary, lineWidth: 2) }
                        }
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(photo == nil && choice == emoji ? .isSelected : [])
            }

            Button { choosingEmoji = true } label: {
                Image(systemName: "plus")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(CartographerTheme.primary)
                    .frame(width: 40, height: 40)
                    .background(CartographerTheme.primary.opacity(0.12), in: Circle())
                    .frame(width: 44, height: 44)
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Choose another emoji")
        }
    }

    private var aboutFields: some View {
        Section {
            TextField("Display name", text: $name)
                .textContentType(.name)
                .textInputAutocapitalization(.words)
                .accessibilityLabel("Display name")
            TextField("Short bio", text: $bio, axis: .vertical)
                .lineLimit(2...4)
                .accessibilityLabel("Short bio")
        } header: {
            Text("About you")
        } footer: {
            Text("Your name is saved to your account. Your picture and bio are saved on this device.")
        }
    }

    private func save() {
        guard !saving, !cleanName.isEmpty else { return }
        saving = true
        Task {
            defer { saving = false }
            do {
                try await auth.updateProfile(name: cleanName, emoji: emoji, bio: cleanBio, photo: photo)
                dismiss()
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}

private struct CustomEmojiPicker: View {
    @Environment(\.dismiss) private var dismiss
    let choose: (String) -> Void
    private let suggestions = Array("🙃😇🥹😍😋🤗🫡🤭😴🤯👻👽🤖😺🐶🐱🐰🐻🐨🦁🐸🐵🦄🐳🐢🦋🐝🐞🦉🦅🌻🌸🍀🍁🍄🌈⭐️🔥💎❤️⚡️🍎🍉🍕🍦☕️🎨🎧🎮⚽️🏀🎯🛶🚁🛸🏰🗽🗼⛵️🏖️")

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    EmojiInput(choose: choose)
                        .frame(height: 48)
                        .background(.quaternary, in: Capsule())
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 50), spacing: 8)], spacing: 8) {
                        ForEach(suggestions, id: \.self) { character in
                            Button { choose(String(character)) } label: {
                                Text(String(character)).font(.system(size: 28)).fixedSize().frame(width: 48, height: 48)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding()
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Choose an Emoji")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

private struct EmojiInput: UIViewRepresentable {
    let choose: (String) -> Void

    final class Field: UITextField {
        var choose: ((String) -> Void)?

        override var textInputContextIdentifier: String? { "Cartographer.Emoji" }
        override var textInputMode: UITextInputMode? {
            UITextInputMode.activeInputModes.first { $0.primaryLanguage == "emoji" } ?? super.textInputMode
        }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            if window != nil {
                DispatchQueue.main.async { [weak self] in
                    guard let self, self.window != nil else { return }
                    self.becomeFirstResponder()
                }
            }
        }

        @objc func changed() {
            guard markedTextRange == nil, let text else { return }
            self.text = ""
            // Keep joined emoji and skin-tone variants together as one Character.
            guard let character = text.first(where: { char in
                let scalars = char.unicodeScalars
                guard let first = scalars.first, first.properties.isEmoji else { return false }
                return first.properties.isEmojiPresentation || scalars.count > 1 ||
                    (first.value > 255 && !first.properties.isEmojiModifier)
            }) else {
                placeholder = "Enter or paste an emoji"
                return
            }
            resignFirstResponder()
            choose?(String(character))
        }
    }

    func makeUIView(context: Context) -> Field {
        let field = Field()
        field.placeholder = "Type or paste an emoji"
        field.textAlignment = .center
        field.autocorrectionType = .no
        field.autocapitalizationType = .none
        field.addTarget(field, action: #selector(Field.changed), for: .editingChanged)
        return field
    }

    func updateUIView(_ field: Field, context: Context) {
        field.choose = choose
    }
}
