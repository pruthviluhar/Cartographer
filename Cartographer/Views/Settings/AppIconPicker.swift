import SwiftUI
import UIKit

struct AppIconPicker: View {
    private enum Icon: String, CaseIterable {
        case system = "System"
        case light = "Light"
        case dark = "Dark"
        case mono = "Mono"

        var asset: String? { self == .system ? nil : "Cartographer" + rawValue }
    }

    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.colorScheme) private var scheme
    @AppStorage("appearanceMode") private var appearance = "system"
    @State private var icons = IconPreference.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Toggle(isOn: Binding(
                get: { icons.matchesApp },
                set: { icons.setMatching($0, appearance: appearance, scheme: scheme) }
            )) {
                Label("Match App Appearance", systemImage: "circle.lefthalf.filled")
                    .font(.subheadline.weight(.medium))
            }
            .tint(CartographerTheme.primary)
            .disabled(icons.busy || !UIApplication.shared.supportsAlternateIcons)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6),
                                     count: typeSize.isAccessibilitySize ? 2 : 4), spacing: 14) {
                ForEach(Icon.allCases, id: \.self) { icon in
                    let selected = icons.current == icon.asset
                    Button { icons.select(icon.asset) } label: {
                        VStack(spacing: 8) {
                            preview(icon)
                                .overlay(alignment: .bottomTrailing) {
                                    if icons.busy && icons.target == icon.asset {
                                        ProgressView().controlSize(.small).padding(4)
                                            .background(.regularMaterial, in: Circle())
                                    } else if selected {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: 20, weight: .bold))
                                            .foregroundStyle(.white, CartographerTheme.primary)
                                            .background(.white, in: Circle())
                                            .overlay(Circle().stroke(CartographerTheme.cardBackground, lineWidth: 2))
                                            .offset(x: 3, y: 3)
                                    }
                                }
                            Text(icon.rawValue)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(selected ? CartographerTheme.primary : CartographerTheme.textPrimary)
                        }
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(icon.rawValue + " app icon")
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            .disabled(icons.busy || !UIApplication.shared.supportsAlternateIcons)
            Text(UIApplication.shared.supportsAlternateIcons
                 ? (icons.matchesApp
                    ? "The icon follows the app’s light or dark appearance. Choosing an icon switches to manual mode."
                    : "System follows the Home Screen icon style. Light, Dark and Mono keep your chosen artwork.")
                 : "This device doesn’t support changing app icons.")
                .font(.footnote)
                .foregroundStyle(CartographerTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 16)
        .alert("Couldn’t change app icon", isPresented: Binding(
            get: { icons.errorMessage != nil }, set: { if !$0 { icons.errorMessage = nil } }
        )) {
            Button("OK") { icons.errorMessage = nil }
        } message: { Text(icons.errorMessage ?? "") }
    }

    private func preview(_ icon: Icon) -> some View {
        Image((icon.asset ?? "CartographerLight") + "Preview")
            .resizable()
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                if icon == .system {
                    Image("CartographerDarkPreview").resizable()
                        .mask { HStack(spacing: 0) { Color.clear; Color.black } }
                }
            }
            .frame(maxWidth: 54)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .accessibilityHidden(true)
    }

}

@MainActor @Observable
final class IconPreference {
    static let shared = IconPreference()
    private(set) var matchesApp = UserDefaults.standard.bool(forKey: "matchAppIcon")
    private(set) var current = UIApplication.shared.alternateIconName
    private(set) var busy = false
    private(set) var target: String?
    var errorMessage: String?
    private var revision = 0

    static func matchingAsset(_ appearance: String, scheme: ColorScheme) -> String {
        let dark = appearance == "dark" || (appearance == "system" && scheme == .dark)
        return dark ? "CartographerDark" : "CartographerLight"
    }

    func setMatching(_ value: Bool, appearance: String, scheme: ColorScheme) {
        matchesApp = value
        UserDefaults.standard.set(value, forKey: "matchAppIcon")
        if value { sync(appearance: appearance, scheme: scheme) }
    }

    func sync(appearance: String, scheme: ColorScheme) {
        if !busy { current = UIApplication.shared.alternateIconName }
        guard matchesApp else { return }
        change(to: Self.matchingAsset(appearance, scheme: scheme))
    }

    func select(_ asset: String?) {
        matchesApp = false
        UserDefaults.standard.set(false, forKey: "matchAppIcon")
        change(to: asset)
    }

    private func change(to asset: String?) {
        let app = UIApplication.shared
        guard app.supportsAlternateIcons else { return }
        if busy && target == asset { return }
        target = asset
        revision += 1
        guard !busy, app.applicationState == .active, app.alternateIconName != asset else { return }
        busy = true
        Task {
            defer { busy = false }
            while app.applicationState == .active {
                let requested = target
                let version = revision
                do {
                    try await app.setAlternateIconName(requested)
                    current = requested
                } catch {
                    current = app.alternateIconName
                    errorMessage = error.localizedDescription
                    break
                }
                if version == revision || current == target { break }
            }
        }
    }
}

struct IconAppearanceSync: ViewModifier {
    @Environment(\.scenePhase) private var phase
    @Environment(\.colorScheme) private var scheme
    @AppStorage("appearanceMode") private var appearance = "system"

    func body(content: Content) -> some View {
        content
            .onChange(of: phase, initial: true) { _, _ in refresh() }
            .onChange(of: appearance) { _, _ in refresh() }
            .onChange(of: scheme) { _, _ in refresh() }
    }

    private func refresh() {
        if phase == .active { IconPreference.shared.sync(appearance: appearance, scheme: scheme) }
    }
}
