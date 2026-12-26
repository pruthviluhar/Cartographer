import SwiftUI
import MapKit

struct MapPreferences: DynamicProperty {
    @AppStorage("defaultMapStyle") private var style = "standard"
    @AppStorage("realisticElevation") private var realistic = true
    @AppStorage("showUserLocation") var showUser = true
    @AppStorage("showCompass") var compass = true

    var mapStyle: MapStyle {
        let elevation: MapStyle.Elevation = realistic ? .realistic : .flat
        switch style {
        case "hybrid": return .hybrid(elevation: elevation)
        case "satellite": return .imagery(elevation: elevation)
        default: return .standard(elevation: elevation)
        }
    }
}
