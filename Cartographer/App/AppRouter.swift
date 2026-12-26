//
//  AppRouter.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 24/08/26.
//


import SwiftUI

@Observable
final class AppRouter {

    // MARK: - Destinations

    enum Destination {
        case welcome
        case login
        case signUp
        case forgotPassword
        case home
    }

    var destination: Destination = .welcome

    // MARK: - Backward Compatibility

    var showHome: Bool {
        get {
            destination == .home
        }
        set {
            destination = newValue ? .home : .welcome
        }
    }

    // MARK: - Navigation

    func goToWelcome() {
        destination = .welcome
    }

    func goToLogin() {
        destination = .login
    }

    func goToSignUp() {
        destination = .signUp
    }

    func goToForgotPassword() {
        destination = .forgotPassword
    }

    func goToHome() {
        destination = .home
    }
}
