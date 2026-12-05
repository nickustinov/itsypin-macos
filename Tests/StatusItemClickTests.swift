import XCTest

final class StatusItemClickTests: XCTestCase {
    private let claude = PinnedSite(name: "Claude", url: "https://claude.ai")
    private let bubble = PinnedSite(name: "Dashboard", url: "https://example.com", displayMode: .bubble)

    func testWithoutAClickSiteEveryClickShowsTheMenu() {
        XCTAssertEqual(resolve(isRightClick: false, clickSiteID: nil), .showMenu)
        XCTAssertEqual(resolve(isRightClick: true, clickSiteID: nil), .showMenu)
    }

    func testLeftClickOpensTheClickSite() {
        XCTAssertEqual(resolve(isRightClick: false, clickSiteID: claude.id), .openSite(claude.id))
    }

    func testRightClickShowsTheMenuEvenWithAClickSite() {
        XCTAssertEqual(resolve(isRightClick: true, clickSiteID: claude.id), .showMenu)
    }

    func testControlClickCountsAsARightClick() {
        XCTAssertEqual(resolve(isRightClick: false, isControlHeld: true, clickSiteID: claude.id), .showMenu)
    }

    func testARemovedClickSiteFallsBackToTheMenu() {
        XCTAssertEqual(resolve(isRightClick: false, clickSiteID: UUID()), .showMenu)
    }

    func testABubbleSiteNeverOpensFromTheMenuBar() {
        XCTAssertEqual(resolve(isRightClick: false, clickSiteID: bubble.id), .showMenu)
    }

    private func resolve(isRightClick: Bool, isControlHeld: Bool = false, clickSiteID: UUID?) -> StatusItemClick {
        StatusItemClick.resolve(
            isRightClick: isRightClick,
            isControlHeld: isControlHeld,
            clickSiteID: clickSiteID,
            sites: [claude, bubble]
        )
    }
}
