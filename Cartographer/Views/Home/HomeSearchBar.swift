//
//  HomeSearchBar.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 30/08/26.
//

import SwiftUI

struct HomeSearchBar: View {

    @Binding var text: String

    var body: some View {

        HStack(spacing: 10) {

            Image(systemName: "magnifyingglass")
                .font(.system(
                    size: 14,
                    weight: .medium
                ))
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )

            TextField(
                "Search your maps...",
                text: $text
            )
            .font(.system(size: 14))
        }
        .padding(.horizontal, 15)
        .frame(height: 44)
        .background(
            Color.white.opacity(0.75)
        )
        .clipShape(
            RoundedRectangle(
                cornerRadius: 15,
                style: .continuous
            )
        )
        .overlay {
            RoundedRectangle(
                cornerRadius: 15,
                style: .continuous
            )
            .stroke(
                Color.white.opacity(0.8),
                lineWidth: 1
            )
        }
    }
}
