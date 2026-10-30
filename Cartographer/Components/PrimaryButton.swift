//
//  PrimaryButton.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 30/08/26.
//

import SwiftUI

struct PrimaryButton: View {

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

            HStack {

                Spacer()

                Text(title)
                    .font(
                        .system(
                            size: 15,
                            weight: .semibold
                        )
                    )

                Spacer()

                if let systemImage {

                    Image(systemName: systemImage)
                        .font(
                            .system(
                                size: 16,
                                weight: .bold
                            )
                        )
                        .foregroundStyle(
                            CartographerTheme.primary
                        )
                        .frame(
                            width: 42,
                            height: 42
                        )
                        .background(.white)
                        .clipShape(Circle())
                        .padding(.trailing, 5)
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                CartographerTheme.primaryGradient
            )
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 28,
                    style: .continuous
                )
            )
        }
        .buttonStyle(.plain)
    }
}
