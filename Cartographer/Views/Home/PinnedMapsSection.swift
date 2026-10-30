//
//  PinnedMapsSection.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 30/08/26.
//

import SwiftUI

struct PinnedMapsSection: View {

    let maps: [MapModel]

    var body: some View {

        VStack(spacing: 12) {

            HStack {

                Text("Pinned Maps")
                    .font(.system(
                        size: 15,
                        weight: .bold
                    ))

                Spacer()

                Button("See All") {
                    print("See all pinned maps")
                }
                .font(.system(
                    size: 12,
                    weight: .semibold
                ))
                .foregroundStyle(
                    CartographerTheme.primary
                )
            }

            if let map = maps.first {

                ZStack(alignment: .bottomLeading) {

                    Group {
                        if UIImage(
                            named: map.thumbnailName
                        ) != nil {

                            Image(map.thumbnailName)
                                .resizable()
                                .scaledToFill()

                        } else {

                            LinearGradient(
                                colors: [
                                    .blue.opacity(0.8),
                                    .purple.opacity(0.8)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        }
                    }
                    .frame(height: 125)
                    .frame(maxWidth: .infinity)
                    .clipped()

                    LinearGradient(
                        colors: [
                            .clear,
                            .black.opacity(0.75)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )

                    VStack(
                        alignment: .leading,
                        spacing: 5
                    ) {

                        Spacer()

                        Text(map.name)
                            .font(.system(
                                size: 16,
                                weight: .bold
                            ))
                            .foregroundStyle(.white)

                        HStack(spacing: 5) {

                            Image(
                                systemName: "mappin"
                            )

                            Text(
                                "\(map.placeCount) Places"
                            )

                            Text("•")

                            Image(
                                systemName: "point.topleft.down.curvedto.point.bottomright.up"
                            )

                            Text(
                                "\(map.routeCount) Routes"
                            )
                        }
                        .font(.system(size: 10))
                        .foregroundStyle(
                            .white.opacity(0.9)
                        )
                    }
                    .padding(15)
                }
                .clipShape(
                    RoundedRectangle(
                        cornerRadius: 18,
                        style: .continuous
                    )
                )
                .overlay(alignment: .topTrailing) {

                    Image(systemName: "heart.fill")
                        .foregroundStyle(.white)
                        .padding(10)
                        .background(
                            .black.opacity(0.15)
                        )
                        .clipShape(Circle())
                        .padding(8)
                }
            }
        }
    }
}
