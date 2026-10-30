//
//  IconButton.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 30/08/26.
//

import SwiftUI

struct IconButton: View {

    let systemImage: String
    let action: () -> Void

    var size: CGFloat = 44

    var body: some View {

        Button(action: action) {

            Image(systemName: systemImage)
                .font(.system(
                    size: 17,
                    weight: .semibold
                ))
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )
                .frame(
                    width: size,
                    height: size
                )
                .background(
                    .ultraThinMaterial
                )
                .clipShape(Circle())
                .overlay {
                    Circle()
                        .stroke(
                            Color.white.opacity(0.8),
                            lineWidth: 1
                        )
                }
        }
        .buttonStyle(.plain)
    }
}
