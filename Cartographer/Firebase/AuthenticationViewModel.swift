//
//  AuthenticationViewModel.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 01/12/26.
//

import SwiftUI
import FirebaseAuth
import Combine

// MARK: - Authentication ViewModel

@MainActor
final class AuthenticationViewModel: ObservableObject {

    // MARK: - Input Properties

    @Published var email: String = ""
    @Published var password: String = ""
    @Published var confirmPassword: String = ""
    @Published var fullName: String = ""

    // MARK: - Authentication State

    @Published private(set) var currentUser: User? {
        didSet {
            if currentUser?.uid != oldValue?.uid { loadProfilePhoto() }
        }
    }
    @Published private(set) var profilePhoto: Data?

    private func loadProfilePhoto() {
        profilePhoto = currentUser.flatMap { ProfilePhotoStore.read(uid: $0.uid) }
    }

    var displayName: String {
        currentUser?.displayName ?? currentUser?.email ?? "Explorer"
    }

    private var profileKey: String? {
        currentUser.map { "Cartographer.profile." + $0.uid }
    }

    private var profileFields: [String: String] {
        guard let profileKey else { return [:] }
        return UserDefaults.standard.dictionary(forKey: profileKey) as? [String: String] ?? [:]
    }

    var profileEmoji: String { profileFields["emoji"] ?? "🧭" }
    var profileBio: String { profileFields["bio"] ?? "Map enthusiast & explorer" }

    func updateProfile(name: String, emoji: String, bio: String, photo: Data?) async throws {
        guard let user = currentUser, let profileKey else { throw CocoaError(.userCancelled) }
        if name != displayName {
            let request = user.createProfileChangeRequest()
            request.displayName = name
            try await request.commitChanges()
        }
        guard user.uid == currentUser?.uid else { throw CocoaError(.userCancelled) }
        if photo != profilePhoto {
            try ProfilePhotoStore.write(photo, uid: user.uid)
            profilePhoto = photo
        }
        UserDefaults.standard.set(["emoji": emoji, "bio": bio], forKey: profileKey)
        currentUser = user
    }

    var isAuthenticated: Bool {
        currentUser != nil
    }

    // MARK: - UI State

    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var successMessage: String?

    // MARK: - Authentication Service

    private let authService: FirebaseAuthService

    // MARK: - Initializer

    init(authService: FirebaseAuthService? = nil) {
        let service = authService ?? FirebaseAuthService()

        self.authService = service
        self.currentUser = service.currentUser
        loadProfilePhoto()
    }


    // MARK: - Sign In

    func signIn() async {

        clearMessages()

        isLoading = true
        defer { isLoading = false }

        do {
            let user = try await authService.signIn(
                email: email,
                password: password
            )

            currentUser = user
            password = ""

        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Create Account

    func createAccount() async {

        clearMessages()

        guard password == confirmPassword else {
            errorMessage = "Passwords do not match."
            return
        }

        guard password.count >= 6 else {
            errorMessage = "Password must contain at least 6 characters."
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let user = try await authService.createAccount(
                email: email,
                password: password
            )

            let name = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
            if !name.isEmpty {
                let change = user.createProfileChangeRequest()
                change.displayName = name
                do { try await change.commitChanges() }
                catch { errorMessage = "Your account was created, but your name could not be saved." }
            }
            currentUser = user

            fullName = ""
            email = ""
            password = ""
            confirmPassword = ""

            successMessage = "Your account has been created successfully."

        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Forgot Password

    func resetPassword() async {

        clearMessages()

        isLoading = true
        defer { isLoading = false }

        do {
            try await authService.sendPasswordReset(
                email: email
            )

            successMessage = "Password reset email sent successfully."

        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Sign Out

    func signOut() {

        clearMessages()

        do {
            try authService.signOut()
            LibraryAlerts.shared.stop()
            currentUser = nil

            email = ""
            password = ""
            confirmPassword = ""
            fullName = ""

        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Clear Messages

    func clearMessages() {
        errorMessage = nil
        successMessage = nil
    }
}
