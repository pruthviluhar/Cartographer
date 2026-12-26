import MapKit
import UIKit

enum MapSnapshotService {
    static func render(region: MKCoordinateRegion, size: CGSize, style: MapStyleOption,
                       camera: MKMapCamera? = nil, dark: Bool, pins: [MapPin], paths: [MapPath]) async throws -> UIImage {
        let options = MKMapSnapshotter.Options()
        options.region = region
        options.size = size
        options.scale = 2
        if let camera { options.camera = camera }
        options.traitCollection = UITraitCollection(userInterfaceStyle: dark ? .dark : .light)
        switch style {
        case .standard: options.preferredConfiguration = MKStandardMapConfiguration()
        case .satellite: options.preferredConfiguration = MKImageryMapConfiguration()
        case .hybrid: options.preferredConfiguration = MKHybridMapConfiguration()
        }
        let snapshot = try await MKMapSnapshotter(options: options).start()
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            snapshot.image.draw(at: .zero)
            for path in paths {
                let line = UIBezierPath()
                line.lineJoinStyle = .round
                for (index, point) in path.points.enumerated() {
                    let p = snapshot.point(for: point.coordinate)
                    if index == 0 { line.move(to: p) } else { line.addLine(to: p) }
                }
                UIColor.systemBlue.setStroke()
                line.lineWidth = 5
                line.stroke()
                for (index, point) in path.points.enumerated() {
                    let p = snapshot.point(for: point.coordinate)
                    let box = CGRect(x: p.x - 11, y: p.y - 11, width: 22, height: 22)
                    UIColor.systemIndigo.setFill()
                    UIBezierPath(ovalIn: box).fill()
                    let text = NSAttributedString(string: String(index + 1), attributes: [.foregroundColor: UIColor.white, .font: UIFont.boldSystemFont(ofSize: 11)])
                    text.draw(at: CGPoint(x: p.x - text.size().width / 2, y: p.y - text.size().height / 2))
                }
            }
            for pin in pins {
                let point = snapshot.point(for: pin.coordinate)
                let rect = CGRect(x: point.x - 16, y: point.y - 16, width: 32, height: 32)
                guard rect.intersects(CGRect(origin: .zero, size: size)) else { continue }
                let circle = UIBezierPath(ovalIn: rect)
                PinDraft.color(pin.tint).setFill()
                circle.fill()
                UIColor.white.setStroke()
                circle.lineWidth = 2
                circle.stroke()
                UIImage(systemName: pin.symbol)?.withTintColor(.white, renderingMode: .alwaysOriginal)
                    .draw(in: rect.insetBy(dx: 8, dy: 8))
            }
        }
    }
}
