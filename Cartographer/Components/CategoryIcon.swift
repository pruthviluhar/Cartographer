//
//  CategoryIcon.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 30/08/26.
//

import SwiftUI

struct CategoryIcon: View {

    let icon: String
    let title: String
    let isSelected: Bool

    var body: some View {

        VStack(spacing: 7) {

            Image(systemName: icon)
                .font(.system(
                    size: 17,
                    weight: .semibold
                ))
                .foregroundStyle(
                    isSelected
                    ? .white
                    : CartographerTheme.primary
                )
                .frame(
                    width: 42,
                    height: 42
                )
                .background(
                    isSelected
                    ? CartographerTheme.primary
                    : CartographerTheme.primary.opacity(0.08)
                )
                .clipShape(Circle())

            Text(title)
                .font(.system(
                    size: 11,
                    weight: .medium
                ))
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
        }
    }
}
