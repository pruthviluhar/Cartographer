//
//  RouteListView.swift
//  Cartographer
//
//  Created by Pruthvi Luhar on 24/08/26.
//

import SwiftUI
import SwiftData

struct RouteListView: View {

    // MARK: - Properties

    let map: MapModel

    // MARK: - Environment

    @Environment(\.dismiss)
    private var dismiss

    // MARK: - SwiftData

    @Query
    private var allRoutes: [RouteModel]

    // MARK: - State

    @State private var showCreateRoute = false
    @State private var selectedRoute: RouteModel?

    // MARK: - Computed Properties

    private var routes: [RouteModel] {

        allRoutes
            .filter {
                $0.map?.id == map.id
            }
            .sorted {
                $0.createdAt > $1.createdAt
            }
    }

    // MARK: - Body

    var body: some View {

        ZStack {

            CartographerTheme.background
                .ignoresSafeArea()

            if routes.isEmpty {

                emptyState

            } else {

                routeList
            }
        }
        .safeAreaInset(
            edge: .top
        ) {

            header
        }

        // MARK: Create Route

        .sheet(
            isPresented: $showCreateRoute
        ) {

            CreateRouteView(
                map: map
            )
        }

        // MARK: Route Detail

        .sheet(
            item: $selectedRoute
        ) { route in

            NavigationStack {
                RouteDetailView(route: route)
            }
        }
    }
}

// MARK: - Header

private extension RouteListView {

    var header: some View {

        HStack(
            alignment: .center,
            spacing: 12
        ) {

            // MARK: Done

            Button {

                dismiss()

            } label: {

                Text("Done")
                    .font(
                        .system(
                            size: 17,
                            weight: .medium
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.primary
                    )
                    .padding(
                        .horizontal,
                        18
                    )
                    .frame(
                        height: 48
                    )
                    .background(
                        .ultraThinMaterial
                    )
                    .clipShape(
                        Capsule()
                    )
                    .overlay {

                        Capsule()
                            .stroke(
                                CartographerTheme.divider,
                                lineWidth: 0.8
                            )
                    }
            }
            .buttonStyle(.plain)

            Spacer()

            // MARK: Add

            Button {

                showCreateRoute = true

            } label: {

                Image(
                    systemName: "plus"
                )
                .font(
                    .system(
                        size: 21,
                        weight: .medium
                    )
                )
                .foregroundStyle(
                    CartographerTheme.primary
                )
                .frame(
                    width: 48,
                    height: 48
                )
                .background(
                    .ultraThinMaterial
                )
                .clipShape(
                    Circle()
                )
                .overlay {

                    Circle()
                        .stroke(
                            CartographerTheme.divider,
                            lineWidth: 0.8
                        )
                }
            }
            .buttonStyle(.plain)
        }
        .padding(
            .horizontal,
            20
        )
        .padding(
            .top,
            8
        )
        .padding(
            .bottom,
            10
        )
        .background(
            CartographerTheme.background
                .opacity(0.96)
        )
    }
}

// MARK: - Empty State

private extension RouteListView {

    var emptyState: some View {

        VStack(
            spacing: 0
        ) {

            Spacer(
                minLength: 20
            )

            VStack(
                spacing: 24
            ) {

                // MARK: Icon

                ZStack {

                    Circle()
                        .fill(
                            CartographerTheme.primary
                                .opacity(0.10)
                        )
                        .frame(
                            width: 160,
                            height: 160
                        )

                    Circle()
                        .fill(
                            CartographerTheme.primary
                                .opacity(0.08)
                        )
                        .frame(
                            width: 132,
                            height: 132
                        )

                    Image(
                        systemName:
                            "point.topleft.down.to.point.bottomright.curvepath"
                    )
                    .font(
                        .system(
                            size: 48,
                            weight: .medium
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.primary
                    )
                }

                // MARK: Text

                VStack(
                    spacing: 10
                ) {

                    Text("No Routes Yet")
                        .font(
                            .system(
                                size: 30,
                                weight: .bold
                            )
                        )
                        .foregroundStyle(
                            CartographerTheme.textPrimary
                        )

                    Text(
                        "Create your first route and connect places\n" +
                        "together on your map."
                    )
                    .font(
                        .system(
                            size: 17,
                            weight: .regular
                        )
                    )
                    .foregroundStyle(
                        CartographerTheme.textSecondary
                    )
                    .multilineTextAlignment(
                        .center
                    )
                    .lineSpacing(5)
                }

                // MARK: Create Route Button

                Button {

                    showCreateRoute = true

                } label: {

                    HStack(
                        spacing: 10
                    ) {

                        Image(
                            systemName: "plus"
                        )
                        .font(
                            .system(
                                size: 20,
                                weight: .semibold
                            )
                        )

                        Text("Create Route")
                            .font(
                                .system(
                                    size: 18,
                                    weight: .semibold
                                )
                            )
                    }
                    .foregroundStyle(
                        .white
                    )
                    .padding(
                        .horizontal,
                        28
                    )
                    .frame(
                        height: 56
                    )
                    .background(
                        CartographerTheme.primary
                    )
                    .clipShape(
                        Capsule()
                    )
                    .shadow(
                        color:
                            CartographerTheme.primary
                            .opacity(0.25),
                        radius: 14,
                        y: 6
                    )
                }
                .buttonStyle(.plain)
            }

            Spacer(
                minLength: 30
            )
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .padding(
            .horizontal,
            20
        )
    }
}

// MARK: - Route List

private extension RouteListView {

    var routeList: some View {

        let items = routes
        return List {
            VStack(alignment: .leading, spacing: 5) {
                Text("Routes")
                    .font(.largeTitle.bold())
                    .foregroundStyle(CartographerTheme.textPrimary)
                Text("\(items.count) " + (items.count == 1 ? "route" : "routes"))
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(CartographerTheme.textSecondary)
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            ForEach(items) { route in
                Button {
                    selectedRoute = route
                } label: {
                    routeCard(route)
                }
                .buttonStyle(.plain)
                .modifier(RouteDeleteSwipe(route: route))
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets(top: 7, leading: 20, bottom: 7, trailing: 20))
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .scrollIndicators(.hidden)
    }

    func routeCard(
        _ route: RouteModel
    ) -> some View {

        HStack(
            spacing: 15
        ) {

            // MARK: Route Icon

            ZStack {

                RoundedRectangle(
                    cornerRadius: 15,
                    style: .continuous
                )
                .fill(
                    CartographerTheme.primary
                        .opacity(0.12)
                )
                .frame(
                    width: 56,
                    height: 56
                )

                Image(
                    systemName:
                        "point.topleft.down.to.point.bottomright.curvepath"
                )
                .font(
                    .system(
                        size: 21,
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.primary
                )
            }

            // MARK: Route Information

            VStack(
                alignment: .leading,
                spacing: 5
            ) {

                Text(
                    route.name
                )
                .font(
                    .system(
                        size: 17,
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textPrimary
                )
                .lineLimit(1)

                HStack(
                    spacing: 12
                ) {

                    Label(
                        "\(route.points.count) points",
                        systemImage:
                            "mappin"
                    )

                    if route.distance > 0 {

                        Label(
                            distanceText(
                                route.distance
                            ),
                            systemImage:
                                "arrow.left.and.right"
                        )
                    }
                }
                .font(
                    .system(
                        size: 12,
                        weight: .medium
                    )
                )
                .foregroundStyle(
                    CartographerTheme.textSecondary
                )
            }

            Spacer()

            Image(
                systemName:
                    "chevron.right"
            )
            .font(
                .system(
                    size: 13,
                    weight: .semibold
                )
            )
            .foregroundStyle(
                CartographerTheme.textSecondary
            )
        }
        .padding(
            .horizontal,
            16
        )
        .padding(
            .vertical,
            14
        )
        .background(
            .ultraThinMaterial
        )
        .clipShape(
            RoundedRectangle(
                cornerRadius: 20,
                style: .continuous
            )
        )
        .overlay {

            RoundedRectangle(
                cornerRadius: 20,
                style: .continuous
            )
            .stroke(
                CartographerTheme.divider,
                lineWidth: 0.8
            )
        }
        .shadow(
            color:
                .black.opacity(0.12),
            radius: 10,
            y: 4
        )
    }
}

// MARK: - Distance

private extension RouteListView {

    func distanceText(
        _ distance: Double
    ) -> String {

        if distance < 1000 {

            return String(
                format: "%.0f m",
                distance
            )
        }

        return String(
            format: "%.1f km",
            distance / 1000
        )
    }
}

struct RouteDeleteSwipe: ViewModifier {
    let route: RouteModel
    @Environment(\.modelContext) private var context
    @State private var confirming = false
    @State private var failed = false

    func body(content: Content) -> some View {
        content
            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                // Keep the row visible until the user confirms the destructive action.
                Button {
                    confirming = true
                } label: {
                    Label("Delete", systemImage: "trash")
                }
                .tint(.red)
            }
            .alert("Delete Route?", isPresented: $confirming) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) {
                    do {
                        try context.deleteRouteReporting(route)
                    } catch {
                        failed = true
                    }
                }
            } message: {
                Text("“\(route.name)” and all its points will be permanently deleted.")
            }
            .alert("Couldn’t delete the route. Please try again.", isPresented: $failed) {}
    }
}

// MARK: - Preview

#Preview {

    let previewMap =
        MapModel(
            name: "Kedarnath Trip"
        )

    let route =
        RouteModel(
            name: "Temple Walking Route",
            distance: 2400,
            estimatedTime: 35,
            map: previewMap
        )

    let point1 =
        RoutePointModel(
            latitude: 30.7352,
            longitude: 79.0669,
            order: 0,
            route: route
        )

    let point2 =
        RoutePointModel(
            latitude: 30.7358,
            longitude: 79.0678,
            order: 1,
            route: route
        )

    route.points = [
        point1,
        point2
    ]

    previewMap.routes = [
        route
    ]

    return RouteListView(
        map: previewMap
    )
}
