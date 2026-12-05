import Foundation

/// Page zoom steps for Zoom In, Zoom Out and Actual Size – Safari's levels.
enum PageZoom {
    static let levels: [Double] = [0.5, 0.75, 0.85, 1.0, 1.15, 1.25, 1.5, 1.75, 2.0, 2.5, 3.0]

    private static let tolerance = 0.001

    static func zoomedIn(from current: Double) -> Double {
        levels.first { $0 > current + tolerance } ?? levels[levels.count - 1]
    }

    static func zoomedOut(from current: Double) -> Double {
        levels.last { $0 < current - tolerance } ?? levels[0]
    }

    /// The value to save for a site: none at actual size.
    static func stored(_ zoom: Double) -> Double? {
        abs(zoom - 1.0) < tolerance ? nil : zoom
    }
}
