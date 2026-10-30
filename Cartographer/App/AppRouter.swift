//
//  AppRouter.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 24/08/26.
//

import SwiftUI

@Observable
final class AppRouter {

    var showHome = false

    func goToHome() {
        showHome = true
    }

    func goToWelcome() {
        showHome = false
    }
}
