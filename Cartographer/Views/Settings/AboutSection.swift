import SwiftUI
import UIKit

enum SettingsInformation: String, Identifiable {
    case privacy = "Privacy Policy"
    case terms = "Terms & Conditions"
    case about = "About Cartographer"
    case whatsNew = "What's New"

    var id: Self { self }

    var accent: Color {
        switch self {
        case .privacy: .teal
        case .terms: .indigo
        case .about: CartographerTheme.primary
        case .whatsNew: .purple
        }
    }

    var symbol: String {
        switch self {
        case .privacy: "hand.raised.fill"
        case .terms: "doc.text.fill"
        case .about: "map.fill"
        case .whatsNew: "sparkles"
        }
    }
}

struct SettingsInformationSheet: View {
    let topic: SettingsInformation
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: 0) {
            heading
                .padding(.horizontal, 24)
                .padding(.top, 26)
                .padding(.bottom, 22)

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    sections
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .textSelection(.enabled)
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .background {
            RadialGradient(colors: [topic.accent.opacity(0.23), .clear],
                           center: .top, startRadius: 0, endRadius: 240)
                .ignoresSafeArea()
        }
        .overlay(alignment: .topTrailing) {
            Button("Close", systemImage: "xmark") { dismiss() }
                .labelStyle(.iconOnly)
                .buttonStyle(.glass)
                .buttonBorderShape(.circle)
                .controlSize(.large)
                .padding(16)
        }
        .presentationDragIndicator(.hidden)
        .presentationDetents(typeSize.isAccessibilitySize ? [.large] : [.fraction(initialHeight), .large])
    }

    private var initialHeight: CGFloat {
        switch topic {
        case .privacy, .terms: 0.84
        case .about: 0.61
        case .whatsNew: 0.73
        }
    }

    private var heading: some View {
        VStack(spacing: 10) {
            Group {
                if topic == .about, let icon = UIImage(named: scheme == .dark ? "CartographerDarkPreview" : "CartographerLightPreview") {
                    Image(uiImage: icon)
                        .resizable()
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                } else {
                    Image(systemName: topic.symbol)
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .glassEffect(.regular.tint(topic.accent), in: Circle())
                }
            }
            .frame(width: 74, height: 74)
            .shadow(color: topic.accent.opacity(0.25), radius: 12, y: 6)
            .accessibilityHidden(true)

            Text(topic.rawValue)
                .font(.system(.title2, design: .rounded, weight: .bold))
                .accessibilityAddTraits(.isHeader)
            if topic == .about || topic == .whatsNew,
               let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String {
                Text("Version \(version)")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
            }
        }
        .multilineTextAlignment(.center)
    }

    private func section(_ icon: String, _ title: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.body.weight(.semibold))
                .foregroundStyle(topic.accent)
                .frame(width: 36, height: 36)
                .background(topic.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 5) {
                Text(title).font(.headline).accessibilityAddTraits(.isHeader)
                Text(text).font(.subheadline).foregroundStyle(.primary.opacity(0.78)).lineSpacing(2)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder private var sections: some View {
        switch topic {
        case .privacy:
            section("internaldrive", "On-device storage",
                    "Cartographer stores your maps, places and routes locally on your device using SwiftData.")
            section("location.fill", "Location access",
                    "Location information is used to display your position and help you create map annotations and routes when those features are enabled.")
            section("person.crop.circle", "Your account",
                    "Firebase Authentication handles sign-in. Each account has a separate local map library on this device. Signing out keeps the library for your next sign-in.")
            section("square.and.arrow.up", "Maps and sharing",
                    "Search, address lookup and directions use Apple Maps services. Map files you share include notes, photos, addresses and route points.")
            section("bell.fill", "Notifications",
                    "Place reminders and map updates are local notifications. Alerts can show map, place and route names on your Lock Screen. Signing out pauses future reminders.")
            section("trash", "Clearing your data",
                    "Clear All Data deletes the current account’s maps, pins, attachments, routes and recent items on this device. It leaves your account, settings and exported copies intact.")
        case .terms:
            section("checkmark.shield", "Responsible use",
                    "By using Cartographer, you agree to use the application responsibly.")
            section("map", "Your content",
                    "Maps, routes and places created in Cartographer are user-generated content stored on your device.")
            section("location.north.fill", "Navigation",
                    "Cartographer provides mapping and route-planning functionality for informational and planning purposes. Always verify important navigation information before relying on it in real-world situations.")
            section("arrow.triangle.2.circlepath", "App updates",
                    "Features may change as the application is updated.")
            section("info.circle", "About these terms",
                    "This screen contains a general application summary and is not a substitute for final legal terms prepared for your published application.")
        case .about:
            section("mappin.and.ellipse", "Save places", "Mark a location with a custom pin, notes and a photo.")
            section("point.topleft.down.to.point.bottomright.curvepath", "Plan routes", "Choose your stops and get walking or driving directions.")
            section("square.and.arrow.up", "Organize and share", "Group places by trip and share a map as an image, link or file.")
        case .whatsNew:
            section("map.fill", "Custom maps", "Create named maps and organize your favorite places.")
            section("mappin", "Saved places", "Add categories and notes to your pins.")
            section("point.topleft.down.to.point.bottomright.curvepath", "Custom routes", "Plan multiple stops and swipe left on a route to delete it.")
            section("slider.horizontal.3", "Personalized settings", "Choose your app icon and select which map updates you want to receive.")
        }
    }
}
