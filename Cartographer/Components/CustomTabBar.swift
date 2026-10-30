//
//  CustomTabBar.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 30/08/26.
//

import SwiftUI

struct CustomTabBar: View {

    @State private var selectedTab = 0

    private let tabs = [
        ("map", "Maps"),
        ("magnifyingglass", "Search"),
        ("safari", "Explore"),
        ("person", "Profile")
    ]

    var body: some View {

        HStack {

            ForEach(
                tabs.indices,
                id: \.self
            ) { index in

                Button {

                    selectedTab = index

                } label: {

                    VStack(spacing: 4) {

                        Image(
                            systemName: tabs[index].0
                        )
                        .font(.system(
                            size: 17,
                            weight: .medium
                        ))

                        Text(tabs[index].1)
                            .font(.system(size: 10))
                    }
                    .foregroundStyle(
                        selectedTab == index
                        ? CartographerTheme.primary
                        : CartographerTheme.textSecondary
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.black.opacity(0.05))
                .frame(height: 1)
        }
    }
}
