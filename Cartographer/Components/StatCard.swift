//
//  StatCard.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 30/08/26.
//

import SwiftUI

struct StatCard: View {

    let value: String
    let title: String

    var body: some View {

        VStack(spacing: 5) {

            Text(value)
                .font(.system(
                    size: 20,
                    weight: .bold
                ))
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )

            Text(title)
                .font(.system(
                    size: 11,
                    weight: .medium
                ))
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            Color.white.opacity(0.8)
        )
        .clipShape(
            RoundedRectangle(
                cornerRadius: 16,
                style: .continuous
            )
        )
    }
}
