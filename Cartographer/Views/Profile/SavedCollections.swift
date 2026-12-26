import SwiftData
import SwiftUI

struct SavedPlacesView: View {
    @Query(sort: \PlaceModel.name) private var places: [PlaceModel]
    @State private var search = ""

    private var matches: [PlaceModel] {
        let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
        return places.filter { place in
            query.isEmpty || [place.name, place.category, place.map?.name ?? "", place.address ?? ""]
                .contains { $0.localizedStandardContains(query) }
        }
    }

    var body: some View {
        let results = matches
        List(results) { place in
            NavigationLink {
                PlaceDetailView(place: place)
            } label: {
                CollectionItem(title: place.name, detail: place.map?.name ?? place.category,
                               icon: place.symbol, color: Color(uiColor: PinDraft.color(place.tintName)))
            }
        }
        .navigationTitle("Saved Places")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $search, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search places or maps")
        .overlay {
            if places.isEmpty {
                ContentUnavailableView("No Saved Places", systemImage: "mappin.circle",
                                       description: Text("Open a map and add a place to see it here."))
            } else if results.isEmpty { ContentUnavailableView.search(text: search) }
        }
    }
}

struct SavedRoutesView: View {
    @State private var selectedRoute: RouteModel?
    @Query(sort: \RouteModel.createdAt, order: .reverse) private var routes: [RouteModel]
    @State private var search = ""

    private var matches: [RouteModel] {
        let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
        return routes.filter {
            query.isEmpty || $0.name.localizedStandardContains(query) ||
                ($0.map?.name ?? "").localizedStandardContains(query)
        }
    }

    var body: some View {
        let results = matches
        List(results) { route in
            Button {
                selectedRoute = route
            } label: {
                HStack {
                    CollectionItem(title: route.name, detail: route.map?.name ?? "Route",
                                   icon: "point.topleft.down.to.point.bottomright.curvepath",
                                   color: CartographerTheme.primary)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.tertiary)
                        .accessibilityHidden(true)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .modifier(RouteDeleteSwipe(route: route))
        }
        .sheet(item: $selectedRoute) { route in
            NavigationStack { RouteDetailView(route: route) }
        }
        .navigationTitle("Saved Routes")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $search, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search routes or maps")
        .overlay {
            if routes.isEmpty {
                ContentUnavailableView("No Saved Routes", systemImage: "map",
                                       description: Text("Open a map and choose Routes to plan your first route."))
            } else if results.isEmpty { ContentUnavailableView.search(text: search) }
        }
    }
}

private struct CollectionItem: View {
    let title: String
    let detail: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon).foregroundStyle(color)
                .frame(width: 36, height: 36)
                .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.body.weight(.medium))
                Text(detail).font(.subheadline).foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
