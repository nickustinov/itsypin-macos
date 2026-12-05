import XCTest

final class PinnedSiteDecodingTests: XCTestCase {
    /// A site as 2.0.0 saved it – before page zoom and bubble screens.
    private let savedBy200 = """
    [{"id":"7B1D2C1E-2F0A-4B53-9C1A-0B6F1E2D3C4B","name":"Claude","url":"https://claude.ai",
      "shortcut":"⌘⌘⌘","useMobileUserAgent":false,"windowWidth":500,"windowHeight":700,
      "displayMode":"bubble","bubblePosition":0.3}]
    """

    func testSitesSavedBy200StillLoad() throws {
        let sites = try JSONDecoder().decode([PinnedSite].self, from: Data(savedBy200.utf8))
        XCTAssertEqual(sites.count, 1)
        XCTAssertEqual(sites[0].windowSize, NSSize(width: 500, height: 700))
        XCTAssertNil(sites[0].pageZoom)
        XCTAssertNil(sites[0].bubbleScreen)
    }

    func testPageZoomAndBubbleScreenAreSaved() throws {
        var site = PinnedSite(name: "Dashboard", url: "https://example.com", displayMode: .bubble)
        site.pageZoom = 1.25
        site.bubbleScreen = "EXTERNAL"

        let decoded = try JSONDecoder().decode(PinnedSite.self, from: JSONEncoder().encode(site))
        XCTAssertEqual(decoded, site)
    }
}
