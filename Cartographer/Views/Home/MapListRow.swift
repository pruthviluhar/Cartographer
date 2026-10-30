//
//  MapListRow.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 30/08/26.
//

import SwiftUI

struct MapListRow: View {

    let map: MapModel

    var body: some View {

        HStack(spacing: 12) {

            // Thumbnail
            Group {
                if UIImage(
                    named: map.thumbnailName
                ) != nil {

                    Image(map.thumbnailName)
                        .resizable()
                        .scaledToFill()

                } else {

                    Image(systemName: "map.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(
                            CartographerTheme.primary
                        )
                        .frame(
                            maxWidth: .infinity,
                            maxHeight: .infinity
                        )
                        .background(
                            CartographerTheme.primary.opacity(0.08)
                        )
                }
            }
            .frame(width: 48, height: 48)
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 12,
                    style: .continuous
                )
            )

            // Information
            VStack(
                alignment: .leading,
                spacing: 4
            ) {

                Text(map.name)
                    .font(.system(
                        size: 14,
                        weight: .semibold
                    ))
                    .foregroundStyle(
                        CartographerTheme.textPrimary
                    )

                HStack(spacing: 4) {

                    Text("\(map.placeCount) Places")

                    if map.routeCount > 0 {

                        Text("•")

                        Text("\(map.routeCount) Routes")
                    }
                }
                .font(.system(size: 11))
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(
                    size: 12,
                    weight: .semibold
                ))
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
        }
        .padding(12)
        .background(
            Color.white.opacity(0.75)
        )
        .clipShape(
            RoundedRectangle(
                cornerRadius: 16,
                style: .continuous
            )
        )
    }
}
