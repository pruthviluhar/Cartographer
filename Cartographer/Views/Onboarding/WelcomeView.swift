//
//  WelcomeView.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 05/09/26.
//

import SwiftUI

struct WelcomeView: View {

    @Environment(AppRouter.self)
    private var router

    @AppStorage("hapticsEnabled") private var haptics = true
    @State private var currentPage = 0
    @State private var appeared = false
    @State private var goingForward = true

    // MARK: - Pages

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            eyebrow: "Your adventure",
            title: "Map your\nstory.",
            description: "Create beautiful maps and keep every adventure together in one place.",
            accent: Color(red: 0.35, green: 0.62, blue: 1.00),
            pins: [
                Pin(label: "Golden Hour Trek", symbol: "sun.max.fill", x: 0.30, y: 0.16),
                Pin(label: "12 Maps", symbol: "map.fill", x: 0.74, y: 0.30),
                Pin(label: "Summit Notes", symbol: "book.fill", x: 0.36, y: 0.44)
            ]
        ),
        OnboardingPage(
            eyebrow: "Save what matters",
            title: "Pin your\nplaces.",
            description: "Save cafés, temples, hotels, viewpoints and every place worth remembering.",
            accent: Color(red: 0.68, green: 0.48, blue: 1.00),
            pins: [
                Pin(label: "Hidden Café", symbol: "cup.and.saucer.fill", x: 0.28, y: 0.18),
                Pin(label: "Old Temple", symbol: "building.columns.fill", x: 0.72, y: 0.29),
                Pin(label: "Sunset Viewpoint", symbol: "binoculars.fill", x: 0.34, y: 0.43)
            ]
        ),
        OnboardingPage(
            eyebrow: "Explore freely",
            title: "Plan your\njourney.",
            description: "Draw routes, organize trips and explore your adventures anytime.",
            accent: Color(red: 0.26, green: 0.84, blue: 0.58),
            pins: [
                Pin(label: "Day 1 · 42 km", symbol: "figure.hiking", x: 0.30, y: 0.17),
                Pin(label: "Route saved", symbol: "point.topleft.down.to.point.bottomright.curvepath.fill", x: 0.70, y: 0.30),
                Pin(label: "Works offline", symbol: "icloud.slash.fill", x: 0.36, y: 0.44)
            ]
        )
    ]

    private var page: OnboardingPage { pages[currentPage] }
    private var isLastPage: Bool { currentPage == pages.count - 1 }
    private var progress: CGFloat { CGFloat(currentPage + 1) / CGFloat(pages.count) }

    // MARK: - Body

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {

                background(in: geo)

                // Floating pins over the image
                ZStack {
                    ForEach(Array(page.pins.enumerated()), id: \.element.id) { index, pin in
                        FloatingPin(pin: pin, accent: page.accent, delay: Double(index) * 0.12)
                            .position(
                                x: geo.size.width * pin.x,
                                y: geo.size.height * pin.y
                            )
                    }
                }
                .id(currentPage)
                .frame(width: geo.size.width, height: geo.size.height)
                .allowsHitTesting(false)

                // Bottom editorial content
                VStack(alignment: .leading, spacing: 0) {

                    textBlock
                        .id(currentPage)
                        .transition(textTransition)

                    footer
                        .padding(.top, 34)
                }
                .padding(.horizontal, 26)
                .padding(.bottom, max(geo.safeAreaInsets.bottom, 18) + 14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 30)
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .contentShape(Rectangle())
            .gesture(swipeGesture)
        }
        .ignoresSafeArea()
        .sensoryFeedback(.selection, trigger: currentPage) { _, _ in haptics }
        .onAppear {
            withAnimation(.spring(response: 0.9, dampingFraction: 0.85)) {
                appeared = true
            }
        }
    }
}

// MARK: - Background

private extension WelcomeView {

    func background(in geo: GeometryProxy) -> some View {
        ZStack {
            Color.black

            Image("OnboardingMountains")
                .resizable()
                .scaledToFill()
                .frame(width: geo.size.width, height: geo.size.height)
                .scaleEffect(1.12)
                .offset(x: CGFloat(1 - currentPage) * 18)
                .clipped()
                .animation(.easeInOut(duration: 0.7), value: currentPage)

            // Tint that matches the active page
            page.accent
                .opacity(0.18)
                .blendMode(.softLight)
                .animation(.easeInOut(duration: 0.6), value: currentPage)

            // Bottom fade for text
            LinearGradient(
                stops: [
                    .init(color: .clear, location: 0.0),
                    .init(color: .clear, location: 0.32),
                    .init(color: .black.opacity(0.45), location: 0.55),
                    .init(color: .black.opacity(0.88), location: 0.78),
                    .init(color: .black, location: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .frame(width: geo.size.width, height: geo.size.height)
        .clipped()
        .ignoresSafeArea()
    }
}

// MARK: - Text

private extension WelcomeView {

    var textBlock: some View {
        VStack(alignment: .leading, spacing: 0) {

            HStack(spacing: 8) {
                Circle()
                    .fill(page.accent)
                    .frame(width: 7, height: 7)
                    .shadow(color: page.accent, radius: 6)

                Text(page.eyebrow.uppercased())
                    .font(.system(size: 12, weight: .semibold))
                    .tracking(1.8)
                    .foregroundStyle(.white.opacity(0.75))
            }
            .padding(.bottom, 16)

            Text(page.title)
                .font(.system(size: 54, weight: .heavy, design: .rounded))
                .tracking(-2)
                .lineSpacing(-4)
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)

            Text(page.description)
                .font(.system(size: 17, weight: .regular))
                .foregroundStyle(.white.opacity(0.72))
                .lineSpacing(5)
                .padding(.top, 18)
                .padding(.trailing, 30)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    var textTransition: AnyTransition {
        let edgeIn: Edge = goingForward ? .trailing : .leading
        let edgeOut: Edge = goingForward ? .leading : .trailing
        return .asymmetric(
            insertion: .move(edge: edgeIn).combined(with: .opacity),
            removal: .move(edge: edgeOut).combined(with: .opacity)
        )
    }
}

// MARK: - Footer

private extension WelcomeView {

    var footer: some View {
        HStack(alignment: .center) {

            // Page counter
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(String(format: "%02d", currentPage + 1))
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .contentTransition(.numericText())

                    Text("/ \(String(format: "%02d", pages.count))")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.45))
                }

                HStack(spacing: 5) {
                    ForEach(pages.indices, id: \.self) { index in
                        Capsule()
                            .fill(index == currentPage ? page.accent : .white.opacity(0.25))
                            .frame(width: index == currentPage ? 26 : 8, height: 4)
                    }
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: currentPage)

            Spacer()

            actionButton
        }
    }

    @ViewBuilder
    var actionButton: some View {
        if isLastPage {
            Button {
                openLogin()
            } label: {
                HStack(spacing: 10) {
                    Text("Get Started")
                        .font(.system(size: 17, weight: .semibold, design: .rounded))

                    Image(systemName: "arrow.right")
                        .font(.system(size: 15, weight: .bold))
                }
                .foregroundStyle(.black)
                .padding(.horizontal, 26)
                .frame(height: 64)
                .background(.white, in: Capsule())
                .shadow(color: page.accent.opacity(0.55), radius: 20, y: 8)
            }
            .buttonStyle(PressableButtonStyle())
            .transition(.scale(scale: 0.6, anchor: .trailing).combined(with: .opacity))
        } else {
            Button {
                next()
            } label: {
                ZStack {
                    // Track
                    Circle()
                        .stroke(.white.opacity(0.2), lineWidth: 3)

                    // Progress
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(
                            page.accent,
                            style: StrokeStyle(lineWidth: 3, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .shadow(color: page.accent.opacity(0.8), radius: 6)

                    // Core
                    Circle()
                        .fill(.white)
                        .padding(7)

                    Image(systemName: "arrow.right")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.black)
                }
                .frame(width: 76, height: 76)
            }
            .buttonStyle(PressableButtonStyle())
            .transition(.scale(scale: 0.6, anchor: .trailing).combined(with: .opacity))
        }
    }
}

// MARK: - Navigation

private extension WelcomeView {

    func next() {
        guard currentPage < pages.count - 1 else {
            openLogin()
            return
        }
        goingForward = true
        withAnimation(.spring(response: 0.5, dampingFraction: 0.86)) {
            currentPage += 1
        }
    }

    func previous() {
        guard currentPage > 0 else { return }
        goingForward = false
        withAnimation(.spring(response: 0.5, dampingFraction: 0.86)) {
            currentPage -= 1
        }
    }

    func openLogin() {
        withAnimation(.easeInOut(duration: 0.35)) {
            router.goToLogin()
        }
    }

    var swipeGesture: some Gesture {
        DragGesture(minimumDistance: 30)
            .onEnded { value in
                let dx = value.translation.width
                let dy = value.translation.height
                guard abs(dx) > abs(dy) else { return }

                if dx < -40 {
                    next()
                } else if dx > 40 {
                    previous()
                }
            }
    }
}

// MARK: - Floating Pin

private struct FloatingPin: View {

    let pin: Pin
    let accent: Color
    let delay: Double

    @State private var shown = false
    @State private var floating = false

    var body: some View {
        HStack(spacing: 9) {
            Image(systemName: pin.symbol)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 28, height: 28)
                .background(accent.gradient, in: Circle())

            Text(pin.label)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
        }
        .padding(.leading, 6)
        .padding(.trailing, 14)
        .padding(.vertical, 6)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(Capsule().strokeBorder(.white.opacity(0.22), lineWidth: 0.6))
        .shadow(color: .black.opacity(0.25), radius: 14, y: 8)
        .environment(\.colorScheme, .dark)
        .scaleEffect(shown ? 1 : 0.6)
        .opacity(shown ? 1 : 0)
        .offset(y: floating ? -6 : 6)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(delay)) {
                shown = true
            }
            withAnimation(
                .easeInOut(duration: 2.4 + delay * 2)
                    .repeatForever(autoreverses: true)
                    .delay(delay)
            ) {
                floating = true
            }
        }
    }
}

// MARK: - Button Style

private struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.92 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// MARK: - Models

private struct Pin: Identifiable {
    let id = UUID()
    let label: String
    let symbol: String
    let x: CGFloat   // 0...1 of screen width
    let y: CGFloat   // 0...1 of screen height
}

private struct OnboardingPage {
    let eyebrow: String
    let title: String
    let description: String
    let accent: Color
    let pins: [Pin]
}

// MARK: - Preview

#Preview {
    WelcomeView()
        .environment(AppRouter())
}
