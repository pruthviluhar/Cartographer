//
//  GlassCard.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 30/08/26.
//

import SwiftUI

struct GlassCard<Content: View>: View {

    private let content: Content

    init(
        @ViewBuilder content: () -> Content
    ) {
        self.content = content()
    }

    var body: some View {
        content
            .padding()
            .background(.ultraThinMaterial)
            .clipShape(
                RoundedRectangle(
                    cornerRadius: CartographerTheme.cornerRadius,
                    style: .continuous
                )
            )
            .overlay {
                RoundedRectangle(
                    cornerRadius: CartographerTheme.cornerRadius,
                    style: .continuous
                )
                .stroke(
                    Color.white.opacity(0.7),
                    lineWidth: 1
                )
            }
            .shadow(
                color: .black.opacity(
                    CartographerTheme.cardShadowOpacity
                ),
                radius: CartographerTheme.cardShadowRadius,
                x: 0,
                y: 5
            )
    }
}
