//
//  LoginView.swift
//  Cartographer
//

import SwiftUI
import FirebaseCore

struct LoginView: View {

    // MARK: - ViewModel

    @ObservedObject var viewModel: AuthenticationViewModel

    // MARK: - Navigation Actions

    var onSignUp: () -> Void
    var onForgotPassword: () -> Void

    // MARK: - Local State

    @State private var showPassword = false
    @State private var routeProgress: CGFloat = 0
    @State private var travelerProgress: CGFloat = 0
    @State private var pinsVisible = false
    @State private var sheetVisible = false
    @FocusState private var focusedField: Field?

    private enum Field { case email, password }

    // MARK: - Theme

    private let deepBlue = Color(red: 0.02, green: 0.20, blue: 0.62)
    private let lightBlue = Color(red: 0.0, green: 0.48, blue: 1.0)
    private let heroHeight: CGFloat = 330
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

    // MARK: - Animations

    private func startAnimations() {
        withAnimation(.easeInOut(duration: 1.8).delay(0.2)) {
            routeProgress = 1
        }
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.3)) {
            pinsVisible = true
        }
        sheetVisible = true

        withAnimation(
            .linear(duration: 3.2)
                .delay(2.2)
                .repeatForever(autoreverses: false)
        ) {
            travelerProgress = 1
        }
    }

    // MARK: - Hero

    private var hero: some View {
        ZStack(alignment: .topLeading) {

            LoginContourLines()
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

            LoginRouteShape(points: Self.waypoints)
                .trim(from: 0, to: routeProgress)
                .stroke(
                    Color.white.opacity(0.85),
                    style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [2, 8])
                )

            LoginTraveler(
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
                            .delay(0.4 + Double(index) * 0.35),
                        value: pinsVisible
                    )
            }
        }
        .padding(.horizontal, 44)
        .padding(.top, 56)
        .padding(.bottom, 140)
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 6) {
            Spacer()

            Text("Cartographer")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Text("Pin places. Plan routes. Share maps.")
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

    // MARK: - Bottom Sheet

    private var sheet: some View {
        VStack(alignment: .leading, spacing: 20) {

            Capsule()
                .fill(Color.secondary.opacity(0.3))
                .frame(width: 36, height: 5)
                .frame(maxWidth: .infinity)

            VStack(alignment: .leading, spacing: 4) {
                Text("Welcome back")
                    .font(.title2.weight(.bold))
                Text("Sign in to open your maps.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .loginStaggerIn(sheetVisible, index: 0)

            messages
                .id(messagesID)

            VStack(spacing: 12) {
                emailField
                    .loginStaggerIn(sheetVisible, index: 1)

                passwordField
                    .loginStaggerIn(sheetVisible, index: 2)

                HStack {
                    Spacer()
                    Button("Forgot password?", action: onForgotPassword)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(lightBlue)
                }
                .loginStaggerIn(sheetVisible, index: 3)
            }

            signInButton
                .loginStaggerIn(sheetVisible, index: 4)

            HStack(spacing: 4) {
                Text("New explorer?")
                    .foregroundStyle(.secondary)
                Button("Create an account", action: onSignUp)
                    .fontWeight(.semibold)
                    .foregroundStyle(lightBlue)
            }
            .font(.subheadline)
            .frame(maxWidth: .infinity)
            .loginStaggerIn(sheetVisible, index: 5)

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

    // MARK: - Fields

    private var emailField: some View {
        field(icon: "envelope.fill", isFocused: focusedField == .email) {
            TextField("Email", text: $viewModel.email)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .textContentType(.emailAddress)
                .submitLabel(.next)
                .focused($focusedField, equals: .email)
                .onSubmit { focusedField = .password }
        }
    }

    private var passwordField: some View {
        field(icon: "lock.fill", isFocused: focusedField == .password) {
            HStack(spacing: 8) {
                passwordInput
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .textContentType(.password)
                    .submitLabel(.go)
                    .focused($focusedField, equals: .password)
                    .onSubmit { signIn() }

                Button {
                    showPassword.toggle()
                } label: {
                    Image(systemName: showPassword ? "eye.slash" : "eye")
                        .foregroundStyle(.secondary)
                }
                .accessibilityLabel(showPassword ? "Hide password" : "Show password")
            }
        }
    }

    @ViewBuilder
    private var passwordInput: some View {
        if showPassword {
            TextField("Password", text: $viewModel.password)
        } else {
            SecureField("Password", text: $viewModel.password)
        }
    }

    private func field<Content: View>(
        icon: String,
        isFocused: Bool,
        @ViewBuilder content: () -> Content
    ) -> some View {
        let iconColor: Color = isFocused ? lightBlue : Color.secondary
        let borderColor: Color = isFocused ? lightBlue : Color.clear

        return HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15))
                .foregroundStyle(iconColor)
                .frame(width: 20)

            content()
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
        .animation(.easeInOut(duration: 0.15), value: isFocused)
    }

    // MARK: - Sign In Button

    private var signInButton: some View {
        Button(action: signIn) {
            ZStack {
                if viewModel.isLoading {
                    ProgressView().tint(.white)
                } else {
                    HStack(spacing: 8) {
                        Text("Sign In")
                        Image(systemName: "location.fill")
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

    private func signIn() {
        focusedField = nil
        Task { await viewModel.signIn() }
    }

    // MARK: - Route Data (unit coordinates)

    private static let waypoints: [CGPoint] = [
        CGPoint(x: 0.05, y: 0.82),
        CGPoint(x: 0.35, y: 0.42),
        CGPoint(x: 0.65, y: 0.72),
        CGPoint(x: 0.95, y: 0.15)
    ]

    private struct PinInfo {
        let point: CGPoint
        let symbol: String
        let tint: Color
    }

    private static let pins: [PinInfo] = [
        PinInfo(point: waypoints[0], symbol: "figure.hiking", tint: .blue),
        PinInfo(point: waypoints[1], symbol: "cup.and.saucer.fill", tint: .brown),
        PinInfo(point: waypoints[2], symbol: "camera.fill", tint: .orange),
        PinInfo(point: waypoints[3], symbol: "flag.fill", tint: .red)
    ]
}

// MARK: - Route Shape

private struct LoginRouteShape: Shape {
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

private struct LoginContourLines: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let lineCount = 16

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

private struct LoginTraveler: View, Animatable {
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
        let fullPath = LoginRouteShape(points: points).path(in: rect)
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

private struct LoginStaggerIn: ViewModifier {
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
    func loginStaggerIn(_ visible: Bool, index: Int) -> some View {
        modifier(LoginStaggerIn(visible: visible, index: index))
    }
}

#Preview {
    if FirebaseApp.app() == nil {
        FirebaseApp.configure()
    }

    return LoginView(
        viewModel: AuthenticationViewModel(),
        onSignUp: {},
        onForgotPassword: {}
    )
}
