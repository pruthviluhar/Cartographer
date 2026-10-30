//
//  SecondaryButton.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 30/08/26.
//

import SwiftUI

struct SecondaryButton: View {

    let title: String
    let systemImage: String?
    let action: () -> Void

    init(
        title: String,
        systemImage: String? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.action = action
    }

    var body: some View {

        Button(action: action) {

            HStack(spacing: 8) {

                if let systemImage {
                    Image(systemName: systemImage)
                }

                Text(title)
                    .font(.system(
                        size: 15,
                        weight: .medium
                    ))
            }
            .foregroundStyle(
                CartographerTheme.textPrimary
            )
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(
                Color.white.opacity(0.8)
            )
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 16,
                    style: .continuous
                )
            )
            .overlay {
                RoundedRectangle(
                    cornerRadius: 16,
                    style: .continuous
                )
                .stroke(
                    Color.black.opacity(0.06),
                    lineWidth: 1
                )
            }
        }
        .buttonStyle(.plain)
    }
}
