//
//  AppTheme.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 24/08/26.
//

import SwiftUI
import UIKit

enum CartographerTheme {

    // MARK: - Colors

    static let primary = Color(
        UIColor { traitCollection in
            if traitCollection.userInterfaceStyle == .dark {
                return UIColor(
                    red: 0.30,
                    green: 0.70,
                    blue: 1.00,
                    alpha: 1.0
                )
            } else {
                return UIColor(
                    red: 0.12,
                    green: 0.45,
                    blue: 0.90,
                    alpha: 1.0
                )
            }
        }
    )

    static let primaryLight = Color(
        UIColor { traitCollection in
            if traitCollection.userInterfaceStyle == .dark {
                return UIColor(
                    red: 0.45,
                    green: 0.80,
                    blue: 1.00,
                    alpha: 1.0
                )
            } else {
                return UIColor(
                    red: 0.43,
                    green: 0.37,
                    blue: 1.00,
                    alpha: 1.0
                )
            }
        }
    )

    // MARK: - Primary Background

    static let primaryBackground = Color(
        UIColor { traitCollection in
            if traitCollection.userInterfaceStyle == .dark {
                return UIColor(
                    red: 0.10,
                    green: 0.14,
                    blue: 0.20,
                    alpha: 1.0
                )
            } else {
                return UIColor(
                    red: 0.91,
                    green: 0.95,
                    blue: 1.00,
                    alpha: 1.0
                )
            }
        }
    )

    // MARK: - Main Background

    static let background = Color(
        UIColor { traitCollection in
            if traitCollection.userInterfaceStyle == .dark {
                return UIColor(
                    red: 0.055,
                    green: 0.065,
                    blue: 0.085,
                    alpha: 1.0
                )
            } else {
                return UIColor(
                    red: 0.965,
                    green: 0.970,
                    blue: 0.980,
                    alpha: 1.0
                )
            }
        }
    )

    // MARK: - Card Background

    static let cardBackground = Color(
        UIColor { traitCollection in
            if traitCollection.userInterfaceStyle == .dark {
                return UIColor(
                    red: 0.095,
                    green: 0.105,
                    blue: 0.13,
                    alpha: 1.0
                )
            } else {
                return UIColor.white
            }
        }
    )

    // MARK: - Secondary Background

    static let secondaryBackground = Color(
        UIColor { traitCollection in
            if traitCollection.userInterfaceStyle == .dark {
                return UIColor(
                    red: 0.075,
                    green: 0.085,
                    blue: 0.105,
                    alpha: 1.0
                )
            } else {
                return UIColor(
                    red: 0.94,
                    green: 0.95,
                    blue: 0.97,
                    alpha: 1.0
                )
            }
        }
    )

    // MARK: - Text

    static let textPrimary = Color(
        UIColor { traitCollection in
            if traitCollection.userInterfaceStyle == .dark {
                return UIColor.white
            } else {
                return UIColor(
                    red: 0.08,
                    green: 0.10,
                    blue: 0.14,
                    alpha: 1.0
                )
            }
        }
    )

    static let textSecondary = Color(
        UIColor { traitCollection in
            if traitCollection.userInterfaceStyle == .dark {
                return UIColor(
                    red: 0.65,
                    green: 0.68,
                    blue: 0.74,
                    alpha: 1.0
                )
            } else {
                return UIColor(
                    red: 0.38,
                    green: 0.41,
                    blue: 0.47,
                    alpha: 1.0
                )
            }
        }
    )

    // MARK: - Divider

    static let divider = Color(
        UIColor { traitCollection in
            if traitCollection.userInterfaceStyle == .dark {
                return UIColor.white.withAlphaComponent(0.08)
            } else {
                return UIColor.black.withAlphaComponent(0.07)
            }
        }
    )

    // MARK: - Annotation Colors

    static let annotationOrange = Color.orange
    static let annotationPink = Color.pink
    static let annotationPurple = Color.purple
    static let annotationBlue = Color.blue
    static let annotationCyan = Color.cyan
    static let annotationGreen = Color.green
    static let annotationGray = Color.gray

    // MARK: - Status Colors

    static let success = Color(
        UIColor { traitCollection in
            if traitCollection.userInterfaceStyle == .dark {
                return UIColor(
                    red: 0.25,
                    green: 0.85,
                    blue: 0.55,
                    alpha: 1.0
                )
            } else {
                return UIColor(
                    red: 0.12,
                    green: 0.65,
                    blue: 0.38,
                    alpha: 1.0
                )
            }
        }
    )

    static let warning = Color(
        UIColor { traitCollection in
            if traitCollection.userInterfaceStyle == .dark {
                return UIColor(
                    red: 1.00,
                    green: 0.70,
                    blue: 0.25,
                    alpha: 1.0
                )
            } else {
                return UIColor(
                    red: 0.90,
                    green: 0.55,
                    blue: 0.08,
                    alpha: 1.0
                )
            }
        }
    )

    static let destructive = Color(
        UIColor { traitCollection in
            if traitCollection.userInterfaceStyle == .dark {
                return UIColor(
                    red: 1.00,
                    green: 0.35,
                    blue: 0.40,
                    alpha: 1.0
                )
            } else {
                return UIColor(
                    red: 0.85,
                    green: 0.15,
                    blue: 0.20,
                    alpha: 1.0
                )
            }
        }
    )

    // MARK: - Gradients

    static let primaryGradient = LinearGradient(
        colors: [
            primary,
            primaryLight
        ],
        startPoint: .leading,
        endPoint: .trailing
    )

    // MARK: - Layout

    static let cornerRadius: CGFloat = 20
    static let smallCornerRadius: CGFloat = 12
    static let largeCornerRadius: CGFloat = 28
    static let horizontalPadding: CGFloat = 20

    // MARK: - Shadows

    static let cardShadowRadius: CGFloat = 12
    static let cardShadowOpacity: CGFloat = 0.08
}
