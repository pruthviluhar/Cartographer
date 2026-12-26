//
//  MainTabView.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 30/08/26.
//

import SwiftUI

struct MainTabView: View {

    @AppStorage("hapticsEnabled") private var haptics = true
    @State private var selectedTab = 0

    var body: some View {

        TabView(selection: $selectedTab) {

            NavigationStack {
                HomeView(
                    onProfileTap: {
                        selectedTab = 3
                    }
                )
            }
            .tabItem {
                Label(
                    "Maps",
                    systemImage: selectedTab == 0
                    ? "map.fill"
                    : "map"
                )
            }
            .tag(0)

            NavigationStack {
                SearchView()
            }
            .tabItem {
                Label(
                    "Search",
                    systemImage: selectedTab == 1
                    ? "magnifyingglass"
                    : "magnifyingglass"
                )
            }
            .tag(1)

            NavigationStack {
                ExploreView()
            }
            .tabItem {
                Label(
                    "Explore",
                    systemImage: selectedTab == 2
                    ? "safari.fill"
                    : "safari"
                )
            }
            .tag(2)

            NavigationStack {
                ProfileView()
            }
            .tabItem {
                Label(
                    "Profile",
                    systemImage: selectedTab == 3
                    ? "person.crop.circle.fill"
                    : "person.crop.circle"
                )
            }
            .tag(3)
        }
        .tint(CartographerTheme.primary)
        .sensoryFeedback(.selection, trigger: selectedTab) { _, _ in haptics }
    }
}

