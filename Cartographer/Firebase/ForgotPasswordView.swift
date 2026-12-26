//
//  ForgotPasswordView.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 01/12/26.
//
//
//  ForgotPasswordView.swift
//  Cartographer
//

import SwiftUI

struct ForgotPasswordView: View {

    // MARK: - ViewModel

    @ObservedObject var viewModel: AuthenticationViewModel

    // MARK: - Navigation

    var onBackToLogin: () -> Void

    // MARK: - Local State

    @State private var routeProgress: CGFloat = 0
    @State private var travelerProgress: CGFloat = 0
    @State private var pinsVisible = false
    @State private var sheetVisible = false
    @FocusState private var isEmailFocused: Bool

    // MARK: - Theme

    private let deepBlue = Color(red: 0.02, green: 0.20, blue: 0.62)
    private let lightBlue = Color(red: 0.0, green: 0.48, blue: 1.0)
    private let heroHeight: CGFloat = 280
    private let overlap: CGFloat = 32
    private let messagesID = "messages"

    private var brandGradient: LinearGradient {
        LinearGradient(
            colors: [lightBlue, deepBlue],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                ZStack(alignment: .top) {
                    Color(uiColor: .systemBackground).ignoresSafeArea()

                    brandGradient
                        .frame(height: heroHeight + 120)
                        .ignoresSafeArea(edges: .top)

                    ScrollViewReader { scroller in
                        ScrollView {
                            VStack(spacing: -overlap) {
                                hero

                                sheet
                                    .frame(
                                        minHeight: max(proxy.size.height - heroHeight + overlap, 0),
                                        alignment: .top
                                    )
                                    .zIndex(1)
                            }
                            .frame(maxWidth: 520)
                            .frame(maxWidth: .infinity)
                        }
                        .scrollBounceBehavior(.always)
                        .scrollDismissesKeyboard(.interactively)
                        .onChange(of: viewModel.errorMessage) { _, _ in
                            scrollToMessages(scroller)
                        }
                        .onChange(of: viewModel.successMessage) { _, _ in
                            scrollToMessages(scroller)
                        }
                    }

                    backButton
                }
            }
            .navigationBarHidden(true)
            .onAppear { startAnimations() }
        }
    }

    private func scrollToMessages(_ scroller: ScrollViewProxy) {
        withAnimation(.easeInOut(duration: 0.3)) {
            scroller.scrollTo(messagesID, anchor: .center)
        }
    }

    // MARK: - Back Button

    private var backButton: some View {
        HStack {
            Button(action: onBackToLogin) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(Color.white.opacity(0.18), in: Circle())
            }
            .accessibilityLabel("Back to sign in")

            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .frame(maxWidth: 520)
        .frame(maxWidth: .infinity)
    }

    // MARK: - Animations

    private func startAnimations() {
        withAnimation(.easeInOut(duration: 1.6).delay(0.2)) {
            routeProgress = 1
        }
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.3)) {
            pinsVisible = true
        }
        sheetVisible = true

        withAnimation(
            .linear(duration: 2.8)
                .delay(2.0)
                .repeatForever(autoreverses: false)
        ) {
            travelerProgress = 1
        }
    }

    // MARK: - Hero

    private var hero: some View {
        ZStack(alignment: .topLeading) {

            ForgotContourLines()
                .stroke(Color.white.opacity(0.10), lineWidth: 1)

            routeLayer

            titleBlock
        }
        .frame(height: heroHeight)
        .clipped()
    }

    private var routeLayer: some View {
        GeometryReader { geo in
            let size = geo.size

            ForgotRouteShape(points: Self.waypoints)
                .trim(from: 0, to: routeProgress)
                .stroke(
                    Color.white.opacity(0.85),
                    style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [2, 8])
                )

            ForgotTraveler(
                points: Self.waypoints,
                size: size,
                progress: travelerProgress,
                tint: lightBlue
            )

            ForEach(Self.pins.indices, id: \.self) { index in
                let pin = Self.pins[index]
                pinView(symbol: pin.symbol, tint: pin.tint)
                    .scaleEffect(pinsVisible ? 1 : 0.1)
                    .opacity(pinsVisible ? 1 : 0)
                    .position(
                        x: size.width * pin.point.x,
                        y: size.height * pin.point.y
                    )
                    .animation(
                        .spring(response: 0.5, dampingFraction: 0.6)
                            .delay(0.4 + Double(index) * 0.4),
                        value: pinsVisible
                    )
            }
        }
        .padding(.horizontal, 44)
        .padding(.top, 60)
        .padding(.bottom, 130)
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 6) {
            Spacer()

            Text("Forgot Password?")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Text("We'll help you find your way back.")
                .font(.subheadline)
                .foregroundStyle(Color.white.opacity(0.8))
        }
        .padding(.horizontal, 28)
        .padding(.bottom, 52)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func pinView(symbol: String, tint: Color) -> some View {
        ZStack {
            Circle()
                .fill(Color.white)
                .frame(width: 38, height: 38)
                .shadow(color: Color.black.opacity(0.2), radius: 6, y: 3)

            Image(systemName: symbol)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(tint)
        }
    }

    // MARK: - Sheet

    private var sheet: some View {
        VStack(alignment: .leading, spacing: 20) {

            Capsule()
                .fill(Color.secondary.opacity(0.3))
                .frame(width: 36, height: 5)
                .frame(maxWidth: .infinity)

            VStack(alignment: .leading, spacing: 6) {
                Text("Reset your password")
                    .font(.title2.weight(.bold))
                Text("Enter your registered email address and we'll send you a password reset link.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineSpacing(3)
            }
            .staggerIn(sheetVisible, index: 0)

            messages
                .id(messagesID)

            emailField
                .staggerIn(sheetVisible, index: 1)

            resetButton
                .staggerIn(sheetVisible, index: 2)

            Button(action: onBackToLogin) {
                HStack(spacing: 7) {
                    Image(systemName: "arrow.left")
                    Text("Back to Sign In")
                        .fontWeight(.semibold)
                }
                .font(.subheadline)
                .foregroundStyle(lightBlue)
                .frame(maxWidth: .infinity)
            }
            .staggerIn(sheetVisible, index: 3)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, 60)
        .frame(maxWidth: .infinity)
        .background(
            UnevenRoundedRectangle(
                topLeadingRadius: 32,
                topTrailingRadius: 32,
                style: .continuous
            )
            .fill(Color(uiColor: .systemBackground))
            .shadow(color: Color.black.opacity(0.12), radius: 16, y: -4)
            .ignoresSafeArea(edges: .bottom)
        )
    }

    // MARK: - Email Field

    private var emailField: some View {
        let iconColor: Color = isEmailFocused ? lightBlue : Color.secondary
        let borderColor: Color = isEmailFocused ? lightBlue : Color.clear

        return HStack(spacing: 12) {
            Image(systemName: "envelope.fill")
                .font(.system(size: 15))
                .foregroundStyle(iconColor)
                .frame(width: 20)

            TextField("Registered email", text: $viewModel.email)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .textContentType(.emailAddress)
                .submitLabel(.send)
                .focused($isEmailFocused)
                .onSubmit { resetPassword() }
        }
        .padding(.horizontal, 16)
        .frame(height: 54)
        .frame(maxWidth: .infinity)
        .background(Color(uiColor: .secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(borderColor, lineWidth: 1.5)
        )
        .animation(.easeInOut(duration: 0.15), value: isEmailFocused)
    }

    // MARK: - Reset Button

    private var resetButton: some View {
        Button(action: resetPassword) {
            ZStack {
                if viewModel.isLoading {
                    ProgressView().tint(.white)
                } else {
                    HStack(spacing: 8) {
                        Text("Send Reset Link")
                        Image(systemName: "paperplane.fill")
                            .font(.system(size: 14))
                    }
                }
            }
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(brandGradient)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: deepBlue.opacity(0.3), radius: 10, y: 5)
        }
        .disabled(viewModel.isLoading)
        .opacity(viewModel.isLoading ? 0.7 : 1)
    }

    // MARK: - Messages

    @ViewBuilder
    private var messages: some View {
        if let error = viewModel.errorMessage {
            messageRow(error, icon: "exclamationmark.circle.fill", color: .red)
                .transition(.opacity.combined(with: .move(edge: .top)))
        }
        if let success = viewModel.successMessage {
            messageRow(success, icon: "checkmark.circle.fill", color: .green)
                .transition(.opacity.combined(with: .move(edge: .top)))
        }
    }

    private func messageRow(_ message: String, icon: String, color: Color) -> some View {
        Label(message, systemImage: icon)
            .font(.footnote.weight(.medium))
            .foregroundStyle(color)
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(color.opacity(0.10), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    // MARK: - Actions

    private func resetPassword() {
        isEmailFocused = false
        Task { await viewModel.resetPassword() }
    }

    // MARK: - Route Data (unit coordinates)

    private static let waypoints: [CGPoint] = [
        CGPoint(x: 0.05, y: 0.80),
        CGPoint(x: 0.38, y: 0.35),
        CGPoint(x: 0.70, y: 0.65),
        CGPoint(x: 0.95, y: 0.20)
    ]

    private struct PinInfo {
        let point: CGPoint
        let symbol: String
        let tint: Color
    }

    private static let pins: [PinInfo] = [
        PinInfo(point: waypoints[0], symbol: "questionmark", tint: .orange),
        PinInfo(point: waypoints[1], symbol: "envelope.fill", tint: .blue),
        PinInfo(point: waypoints[2], symbol: "key.fill", tint: .purple),
        PinInfo(point: waypoints[3], symbol: "checkmark", tint: .green)
    ]
}

// MARK: - Route Shape

private struct ForgotRouteShape: Shape {
    let points: [CGPoint]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard points.count > 1 else { return path }

        let scaled = points.map {
            CGPoint(x: rect.minX + $0.x * rect.width,
                    y: rect.minY + $0.y * rect.height)
        }

        path.move(to: scaled[0])
        for i in 1..<scaled.count {
            let p0 = scaled[i - 1]
            let p1 = scaled[i]
            let midX = (p0.x + p1.x) / 2
            path.addCurve(
                to: p1,
                control1: CGPoint(x: midX, y: p0.y),
                control2: CGPoint(x: midX, y: p1.y)
            )
        }
        return path
    }
}

// MARK: - Topographic Contour Lines

private struct ForgotContourLines: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let lineCount = 14

        for i in 0..<lineCount {
            let baseY = rect.height * CGFloat(i) / CGFloat(lineCount - 1)
            let phase = CGFloat(i) * 0.7

            path.move(to: CGPoint(x: 0, y: baseY))

            var x: CGFloat = 0
            while x <= rect.width {
                let y = baseY
                    + sin(x / 46 + phase) * 12
                    + sin(x / 19 + phase * 1.7) * 4
                path.addLine(to: CGPoint(x: x, y: y))
                x += 4
            }
        }
        return path
    }
}

// MARK: - Traveling Dot

private struct ForgotTraveler: View, Animatable {
    var points: [CGPoint]
    var size: CGSize
    var progress: CGFloat
    var tint: Color

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        let rect = CGRect(origin: .zero, size: size)
        let fullPath = ForgotRouteShape(points: points).path(in: rect)
        let current = fullPath
            .trimmedPath(from: 0, to: max(progress, 0.001))
            .currentPoint ?? .zero
        let isVisible = progress > 0.02 && progress < 0.98

        return ZStack {
            Circle()
                .fill(Color.white.opacity(0.30))
                .frame(width: 28, height: 28)
            Circle()
                .fill(Color.white)
                .frame(width: 16, height: 16)
            Circle()
                .fill(tint)
                .frame(width: 9, height: 9)
        }
        .shadow(color: Color.white.opacity(0.6), radius: 8)
        .position(current)
        .opacity(isVisible ? 1 : 0)
    }
}

// MARK: - Staggered Entrance

private struct ForgotStaggerIn: ViewModifier {
    let visible: Bool
    let index: Int

    func body(content: Content) -> some View {
        content
            .opacity(visible ? 1 : 0)
            .offset(y: visible ? 0 : 24)
            .animation(
                .spring(response: 0.55, dampingFraction: 0.82)
                    .delay(0.35 + Double(index) * 0.08),
                value: visible
            )
    }
}

private extension View {
    func staggerIn(_ visible: Bool, index: Int) -> some View {
        modifier(ForgotStaggerIn(visible: visible, index: index))
    }
}

#Preview {
    ForgotPasswordView(
        viewModel: AuthenticationViewModel(),
        onBackToLogin: {}
    )
}
