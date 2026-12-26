import SwiftUI
import MapKit

struct MapPin: Equatable {
    let id: UUID
    let name: String
    let latitude: Double
    let longitude: Double
    let symbol: String
    let tint: String

    init(_ place: PlaceModel) {
        id = place.id
        name = place.name
        latitude = place.latitude
        longitude = place.longitude
        symbol = place.symbol
        tint = place.tintName
    }

    var coordinate: CLLocationCoordinate2D { .init(latitude: latitude, longitude: longitude) }
}

struct MapPath: Equatable {
    let points: [MKMapPoint]
    init(_ route: RouteModel) {
        points = route.points.sorted { $0.order < $1.order }.map {
            MKMapPoint(.init(latitude: $0.latitude, longitude: $0.longitude))
        }
    }
    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.points.elementsEqual(rhs.points) { $0.x == $1.x && $0.y == $1.y }
    }
}

private final class SavedPin: MKPointAnnotation {
    let pin: MapPin
    init(_ pin: MapPin) {
        self.pin = pin
        super.init()
        coordinate = pin.coordinate
        title = pin.name
    }
}

private final class PlaceMarker: MKMarkerAnnotationView {
    func configure(_ pin: MapPin) {
        clusteringIdentifier = "places"
        markerTintColor = PinDraft.color(pin.tint)
        glyphImage = UIImage(systemName: pin.symbol)
        displayPriority = .defaultHigh
        accessibilityLabel = pin.name
    }
}

struct CollectionMap: UIViewRepresentable {
    let pins: [MapPin]
    let paths: [MapPath]
    let position: MapCameraPosition
    let style: MapStyleOption
    let realistic: Bool
    let compass: Bool
    let user: Bool
    let selection: CLLocationCoordinate2D?
    let onRegion: (MKCoordinateRegion, CGSize, MKMapCamera) -> Void
    let onSelect: (UUID) -> Void
    let onTap: (CLLocationCoordinate2D) -> Void
    let onOverlap: ([UUID]) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView()
        map.delegate = context.coordinator
        map.isPitchEnabled = false
        map.isRotateEnabled = true
        map.showsCompass = false
        let compassButton = MKCompassButton(mapView: map)
        compassButton.translatesAutoresizingMaskIntoConstraints = false
        map.addSubview(compassButton)
        NSLayoutConstraint.activate([
            compassButton.trailingAnchor.constraint(equalTo: map.safeAreaLayoutGuide.trailingAnchor, constant: -14),
            compassButton.topAnchor.constraint(equalTo: map.safeAreaLayoutGuide.topAnchor, constant: 64)
        ])
        context.coordinator.compassButton = compassButton
        map.showsScale = true
        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.tap(_:)))
        tap.delegate = context.coordinator
        tap.cancelsTouchesInView = false
        map.addGestureRecognizer(tap)
        return map
    }

    func updateUIView(_ map: MKMapView, context: Context) {
        let c = context.coordinator
        let old = c.parent
        c.parent = self
        c.compassButton?.compassVisibility = compass ? .visible : .hidden
        map.showsUserLocation = user
        if !c.ready || style != old.style || realistic != old.realistic {
            let elevation: MKMapConfiguration.ElevationStyle = realistic ? .realistic : .flat
            switch style {
            case .standard: map.preferredConfiguration = MKStandardMapConfiguration(elevationStyle: elevation)
            case .satellite: map.preferredConfiguration = MKImageryMapConfiguration(elevationStyle: elevation)
            case .hybrid: map.preferredConfiguration = MKHybridMapConfiguration(elevationStyle: elevation)
            }
        }
        if !c.ready || pins != old.pins || paths != old.paths {
            map.removeAnnotations(c.annotations)
            map.removeOverlays(map.overlays)
            c.annotations = pins.map { SavedPin($0) as MKPointAnnotation }
            for path in paths where path.points.count > 1 {
                map.addOverlay(MKPolyline(points: path.points, count: path.points.count))
                for (i, point) in path.points.enumerated() {
                    let waypoint = MKPointAnnotation()
                    waypoint.coordinate = point.coordinate
                    waypoint.title = String(i + 1)
                    c.annotations.append(waypoint)
                }
            }
            map.addAnnotations(c.annotations)
        }
        if selection?.latitude != old.selection?.latitude || selection?.longitude != old.selection?.longitude || !c.ready {
            map.removeAnnotation(c.draft)
            if let selection {
                c.draft.coordinate = selection
                map.addAnnotation(c.draft)
            }
        }
        if !c.ready || position != old.position {
            if position.followsUserLocation {
                map.setUserTrackingMode(.follow, animated: true)
            } else if let region = position.region {
                map.setRegion(region, animated: c.ready)
            } else if let camera = position.camera {
                map.setCamera(MKMapCamera(lookingAtCenter: camera.centerCoordinate, fromDistance: camera.distance, pitch: 0, heading: 0), animated: true)
            }
        }
        c.ready = true
    }

    final class Coordinator: NSObject, MKMapViewDelegate, UIGestureRecognizerDelegate {
        var parent: CollectionMap
        weak var compassButton: MKCompassButton?
        var ready = false
        var annotations: [MKPointAnnotation] = []
        let draft = MKPointAnnotation()
        init(_ parent: CollectionMap) { self.parent = parent }

        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
            var view = touch.view
            while let node = view {
                if node is MKAnnotationView || node is UIControl { return false }
                view = node.superview
            }
            return true
        }

        @objc func tap(_ recognizer: UITapGestureRecognizer) {
            guard let map = recognizer.view as? MKMapView else { return }
            parent.onTap(map.convert(recognizer.location(in: map), toCoordinateFrom: map))
        }

        func mapView(_ map: MKMapView, regionDidChangeAnimated animated: Bool) {
            DispatchQueue.main.async { self.parent.onRegion(map.region, map.bounds.size, map.camera) }
        }

        func mapView(_ map: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            if let saved = annotation as? SavedPin {
                let view = map.dequeueReusableAnnotationView(withIdentifier: "saved") as? PlaceMarker ?? PlaceMarker(annotation: annotation, reuseIdentifier: "saved")
                view.annotation = annotation
                view.configure(saved.pin)
                return view
            }
            guard let point = annotation as? MKPointAnnotation, point !== draft else { return nil }
            let view = MKMarkerAnnotationView(annotation: point, reuseIdentifier: nil)
            view.markerTintColor = .systemIndigo
            view.glyphText = point.title
            view.titleVisibility = .hidden
            view.displayPriority = .defaultLow
            return view
        }

        func mapView(_ map: MKMapView, didSelect view: MKAnnotationView) {
            guard let annotation = view.annotation else { return }
            if let cluster = annotation as? MKClusterAnnotation {
                let members = cluster.memberAnnotations.compactMap { $0 as? SavedPin }
                if members.allSatisfy({ MKMapPoint($0.coordinate).distance(to: MKMapPoint(cluster.coordinate)) < 2 }) ||
                    map.region.span.latitudeDelta < 0.001 {
                    parent.onOverlap(members.map { $0.pin.id })
                } else {
                    map.showAnnotations(cluster.memberAnnotations, animated: true)
                }
            } else if let saved = annotation as? SavedPin {
                parent.onSelect(saved.pin.id)
            }
            map.deselectAnnotation(annotation, animated: false)
        }

        func mapView(_ map: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            let renderer = MKPolylineRenderer(overlay: overlay)
            renderer.strokeColor = .systemBlue
            renderer.lineWidth = 5
            renderer.lineJoin = .round
            return renderer
        }
    }
}
