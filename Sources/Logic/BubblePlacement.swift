import Foundation

/// Which screen a bubble lives on and where on it, kept apart from AppKit so it can be tested.
/// A bubble stays on its own screen instead of following whichever screen is active.
enum BubblePlacement {
    /// The bubble's saved screen if it's connected, otherwise the first one – the primary
    /// display, which has the menu bar. Never `NSScreen.main`: that follows the key window.
    static func screen<S>(savedID: String?, in screens: [S], id: (S) -> String?) -> S? {
        if let savedID, let saved = screens.first(where: { id($0) == savedID }) {
            return saved
        }
        return screens.first
    }

    static func screen<S>(containing point: CGPoint, in screens: [S], frame: (S) -> CGRect) -> S? {
        screens.first { frame($0).contains(point) }
    }

    /// A bubble's frame on its edge. `position` runs from 0 (bottom or left) to 1 (top or right).
    /// A window bigger than the screen keeps its origin on the screen.
    static func frame(edge: BubbleEdge, position: CGFloat, size: CGSize, visibleFrame: CGRect) -> CGRect {
        var origin = CGPoint.zero
        switch edge {
        case .right:
            origin.x = visibleFrame.maxX - size.width
            origin.y = visibleFrame.minY + (visibleFrame.height - size.height) * position
            origin.y = max(visibleFrame.minY, min(origin.y, visibleFrame.maxY - size.height))
        case .bottom:
            origin.y = visibleFrame.minY
            origin.x = visibleFrame.minX + (visibleFrame.width - size.width) * position
            origin.x = max(visibleFrame.minX, min(origin.x, visibleFrame.maxX - size.width))
        }
        return NSIntegralRect(CGRect(origin: origin, size: size))
    }

    /// The position along the edge for a window whose origin is here – the inverse of `frame`.
    static func position(edge: BubbleEdge, origin: CGPoint, size: CGSize, visibleFrame: CGRect) -> CGFloat {
        let travelled: CGFloat
        let available: CGFloat
        switch edge {
        case .right:
            travelled = origin.y - visibleFrame.minY
            available = visibleFrame.height - size.height
        case .bottom:
            travelled = origin.x - visibleFrame.minX
            available = visibleFrame.width - size.width
        }
        guard available > 0 else { return 0.5 }
        return max(0, min(1, travelled / available))
    }

    static func cornerFrame(size: CGSize, corner: HotCorner, visibleFrame: CGRect) -> CGRect {
        let x = corner == .bottomLeft ? visibleFrame.minX : visibleFrame.maxX - size.width
        return NSIntegralRect(CGRect(x: x, y: visibleFrame.minY, width: size.width, height: size.height))
    }

    /// The patch of the screen's corner that reveals a hot corner bubble.
    static func hotCornerZone(_ corner: HotCorner, screenFrame: CGRect) -> CGRect {
        let side: CGFloat = 8
        let x = corner == .bottomLeft ? screenFrame.minX : screenFrame.maxX - side
        return CGRect(x: x, y: screenFrame.minY, width: side, height: side)
    }
}
