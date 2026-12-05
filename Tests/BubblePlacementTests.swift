import XCTest

final class BubblePlacementTests: XCTestCase {
    private struct Screen: Equatable {
        let id: String?
        let frame: CGRect
    }

    // A laptop with the menu bar, and an external display to its left
    private let laptop = Screen(id: "LAPTOP", frame: CGRect(x: 0, y: 0, width: 1512, height: 982))
    private let external = Screen(id: "EXTERNAL", frame: CGRect(x: -2560, y: 0, width: 2560, height: 1440))
    private var screens: [Screen] { [laptop, external] }

    // MARK: - Which screen

    func testABubbleStaysOnItsSavedScreen() {
        XCTAssertEqual(BubblePlacement.screen(savedID: "EXTERNAL", in: screens, id: \.id), external)
    }

    func testABubbleWithoutASavedScreenUsesThePrimaryScreen() {
        XCTAssertEqual(BubblePlacement.screen(savedID: nil, in: screens, id: \.id), laptop)
    }

    func testADisconnectedScreenFallsBackToThePrimaryScreen() {
        XCTAssertEqual(BubblePlacement.screen(savedID: "PROJECTOR", in: screens, id: \.id), laptop)
    }

    func testNoScreensMeansNoScreen() {
        XCTAssertNil(BubblePlacement.screen(savedID: "LAPTOP", in: [Screen](), id: \.id))
    }

    func testTheScreenUnderTheCursor() {
        XCTAssertEqual(BubblePlacement.screen(containing: CGPoint(x: -100, y: 500), in: screens, frame: \.frame), external)
        XCTAssertEqual(BubblePlacement.screen(containing: CGPoint(x: 100, y: 500), in: screens, frame: \.frame), laptop)
        XCTAssertNil(BubblePlacement.screen(containing: CGPoint(x: 100, y: 5000), in: screens, frame: \.frame))
    }

    // MARK: - Where on the screen

    private let visible = CGRect(x: 0, y: 80, width: 1000, height: 800)
    private let bubbleSize = CGSize(width: 60, height: 60)

    func testRightEdgeFrame() {
        let frame = BubblePlacement.frame(edge: .right, position: 0.5, size: bubbleSize, visibleFrame: visible)
        XCTAssertEqual(frame, CGRect(x: 940, y: 450, width: 60, height: 60))
    }

    func testBottomEdgeFrame() {
        let frame = BubblePlacement.frame(edge: .bottom, position: 0, size: bubbleSize, visibleFrame: visible)
        XCTAssertEqual(frame, CGRect(x: 0, y: 80, width: 60, height: 60))
    }

    func testAnExpandedWindowTallerThanTheScreenIsKeptOnIt() {
        let frame = BubblePlacement.frame(edge: .right, position: 1, size: CGSize(width: 420, height: 900), visibleFrame: visible)
        XCTAssertEqual(frame.minY, visible.minY)
    }

    func testFrameOnAScreenLeftOfThePrimaryOne() {
        let screenVisible = CGRect(x: -2560, y: 0, width: 2560, height: 1415)
        let frame = BubblePlacement.frame(edge: .right, position: 0, size: bubbleSize, visibleFrame: screenVisible)
        XCTAssertEqual(frame, CGRect(x: -60, y: 0, width: 60, height: 60))
    }

    func testPositionIsTheInverseOfFrame() {
        for edge in BubbleEdge.allCases {
            for position in [0.0, 0.25, 0.5, 1.0] {
                let frame = BubblePlacement.frame(edge: edge, position: position, size: bubbleSize, visibleFrame: visible)
                let back = BubblePlacement.position(edge: edge, origin: frame.origin, size: bubbleSize, visibleFrame: visible)
                XCTAssertEqual(back, position, accuracy: 0.01, "\(edge) \(position)")
            }
        }
    }

    func testPositionIsClampedToTheEdge() {
        let above = BubblePlacement.position(edge: .right, origin: CGPoint(x: 940, y: 5000), size: bubbleSize, visibleFrame: visible)
        let below = BubblePlacement.position(edge: .right, origin: CGPoint(x: 940, y: -5000), size: bubbleSize, visibleFrame: visible)
        XCTAssertEqual(above, 1)
        XCTAssertEqual(below, 0)
    }

    func testPositionOnAScreenTooSmallForTheWindowIsTheMiddle() {
        let tiny = CGRect(x: 0, y: 0, width: 300, height: 300)
        let position = BubblePlacement.position(edge: .right, origin: .zero, size: CGSize(width: 420, height: 650), visibleFrame: tiny)
        XCTAssertEqual(position, 0.5)
    }

    func testCornerFrame() {
        let left = BubblePlacement.cornerFrame(size: bubbleSize, corner: .bottomLeft, visibleFrame: visible)
        let right = BubblePlacement.cornerFrame(size: bubbleSize, corner: .bottomRight, visibleFrame: visible)
        XCTAssertEqual(left, CGRect(x: 0, y: 80, width: 60, height: 60))
        XCTAssertEqual(right, CGRect(x: 940, y: 80, width: 60, height: 60))
    }

    func testHotCornerZoneIsInTheScreensOwnCorner() {
        let zone = BubblePlacement.hotCornerZone(.bottomRight, screenFrame: external.frame)
        XCTAssertEqual(zone, CGRect(x: -8, y: 0, width: 8, height: 8))
        XCTAssertTrue(zone.contains(CGPoint(x: -1, y: 1)))
    }
}
