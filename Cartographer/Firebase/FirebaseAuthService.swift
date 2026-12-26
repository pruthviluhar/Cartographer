//
//  FirebaseAuthService.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 01/12/26.
//


import Foundation
import FirebaseAuth

// MARK: - Firebase Authentication Service

@MainActor
final class FirebaseAuthService {

    // MARK: - Errors

    enum AuthServiceError: LocalizedError {

        case emptyEmail
        case emptyPassword

        var errorDescription: String? {
            switch self {
            case .emptyEmail:
                return "Please enter your email address."

            case .emptyPassword:
                return "Please enter your password."
            }
        }
    }

    // MARK: - Firebase Auth

    private let auth: Auth

    // MARK: - Initializer

    init(auth: Auth = Auth.auth()) {
        self.auth = auth
    }

    // MARK: - Current User

    var currentUser: User? {
        auth.currentUser
    }

    var isAuthenticated: Bool {
        auth.currentUser != nil
    }

    // MARK: - Create Account

    func createAccount(
        email: String,
        password: String
    ) async throws -> User {

        let trimmedEmail = email.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !trimmedEmail.isEmpty else {
            throw AuthServiceError.emptyEmail
        }

        guard !password.isEmpty else {
            throw AuthServiceError.emptyPassword
        }

        let result = try await auth.createUser(
            withEmail: trimmedEmail,
            password: password
        )

        return result.user
    }

    // MARK: - Sign In

    func signIn(
        email: String,
        password: String
    ) async throws -> User {

        let trimmedEmail = email.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !trimmedEmail.isEmpty else {
            throw AuthServiceError.emptyEmail
        }

        guard !password.isEmpty else {
            throw AuthServiceError.emptyPassword
        }

        let result = try await auth.signIn(
            withEmail: trimmedEmail,
            password: password
        )

        return result.user
    }

    // MARK: - Password Reset

    func sendPasswordReset(
        email: String
    ) async throws {

        let trimmedEmail = email.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !trimmedEmail.isEmpty else {
            throw AuthServiceError.emptyEmail
        }

        try await auth.sendPasswordReset(
            withEmail: trimmedEmail
        )
    }

    // MARK: - Sign Out

    func signOut() throws {
        try auth.signOut()
    }
}
