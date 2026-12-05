import XCTest

final class PageZoomTests: XCTestCase {
    func testZoomInStepsToTheNextLevel() {
        XCTAssertEqual(PageZoom.zoomedIn(from: 1.0), 1.15)
        XCTAssertEqual(PageZoom.zoomedIn(from: 1.15), 1.25)
    }

    func testZoomOutStepsToThePreviousLevel() {
        XCTAssertEqual(PageZoom.zoomedOut(from: 1.0), 0.85)
        XCTAssertEqual(PageZoom.zoomedOut(from: 0.85), 0.75)
    }

    func testZoomStopsAtTheEnds() {
        XCTAssertEqual(PageZoom.zoomedIn(from: 3.0), 3.0)
        XCTAssertEqual(PageZoom.zoomedOut(from: 0.5), 0.5)
    }

    func testZoomFromAnOffLevelValueSnapsToTheNearestLevelInThatDirection() {
        // Pinch-to-zoom doesn't change pageZoom, but a stored value could still be off-level
        XCTAssertEqual(PageZoom.zoomedIn(from: 1.1), 1.15)
        XCTAssertEqual(PageZoom.zoomedOut(from: 1.1), 1.0)
    }

    func testActualSizeIsStoredAsNoValue() {
        XCTAssertNil(PageZoom.stored(1.0))
        XCTAssertEqual(PageZoom.stored(1.25), 1.25)
    }
}
