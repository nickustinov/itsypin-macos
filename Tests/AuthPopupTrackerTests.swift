import XCTest

final class AuthPopupTrackerTests: XCTestCase {
    func testSameHostPlaceholderDoesNotAutoCloseOnInitialLoad() {
        // Overseerr opens /login/plex/loading on its own host before redirecting to app.plex.tv
        var tracker = AuthPopupTracker(
            siteHost: "overseerr.local",
            initialURL: URL(string: "https://overseerr.local/login/plex/loading")
        )

        XCTAssertFalse(tracker.hasVisitedExternalHost)
        XCTAssertFalse(tracker.shouldAutoCloseOnFinish(at: URL(string: "https://overseerr.local/login/plex/loading")))

        tracker.recordNavigation(to: URL(string: "https://app.plex.tv/auth/#!?code=abc"))
        XCTAssertTrue(tracker.hasVisitedExternalHost)
        XCTAssertFalse(tracker.shouldAutoCloseOnFinish(at: URL(string: "https://app.plex.tv/auth/#!?code=abc")))
    }

    func testSameHostPopupThatNeverLeavesDoesNotAutoClose() {
        var tracker = AuthPopupTracker(
            siteHost: "192.168.1.50",
            initialURL: URL(string: "http://192.168.1.50:5055/login")
        )

        XCTAssertFalse(tracker.shouldAutoCloseOnFinish(at: URL(string: "http://192.168.1.50:5055/login")))
        XCTAssertFalse(tracker.shouldAutoCloseOnFinish(at: URL(string: "http://192.168.1.50:5055/login/2fa")))
    }

    func testExternalOAuthPopupAutoClosesWhenReturningToSiteHost() {
        var tracker = AuthPopupTracker(
            siteHost: "claude.ai",
            initialURL: URL(string: "https://accounts.google.com/o/oauth2/auth")
        )

        XCTAssertTrue(tracker.hasVisitedExternalHost)
        XCTAssertFalse(tracker.shouldAutoCloseOnFinish(at: URL(string: "https://accounts.google.com/o/oauth2/auth")))
        XCTAssertTrue(tracker.shouldAutoCloseOnFinish(at: URL(string: "https://claude.ai/api/auth/callback")))
    }

    func testImmediateServerRedirectBackFromExternalProviderStillAutoCloses() {
        // Already signed in at the IdP: didFinish never fires on the external host
        var tracker = AuthPopupTracker(
            siteHost: "claude.ai",
            initialURL: URL(string: "https://accounts.google.com/o/oauth2/auth")
        )

        XCTAssertTrue(tracker.shouldAutoCloseOnFinish(at: URL(string: "https://claude.ai/new")))
    }

    func testSameHostOAuthStartRedirectsExternalThenReturnsAndCloses() {
        var tracker = AuthPopupTracker(
            siteHost: "app.example.com",
            initialURL: URL(string: "https://app.example.com/auth/google")
        )

        XCTAssertFalse(tracker.shouldAutoCloseOnFinish(at: URL(string: "https://app.example.com/auth/google")))

        tracker.recordNavigation(to: URL(string: "https://accounts.google.com/o/oauth2/auth"))
        XCTAssertFalse(tracker.shouldAutoCloseOnFinish(at: URL(string: "https://accounts.google.com/o/oauth2/auth")))
        XCTAssertTrue(tracker.shouldAutoCloseOnFinish(at: URL(string: "https://app.example.com/auth/callback")))
    }

    func testBlankPopupDoesNotCountAsExternalHost() {
        var tracker = AuthPopupTracker(
            siteHost: "overseerr.local",
            initialURL: URL(string: "about:blank")
        )

        XCTAssertFalse(tracker.hasVisitedExternalHost)
        XCTAssertFalse(tracker.shouldAutoCloseOnFinish(at: URL(string: "about:blank")))
        XCTAssertFalse(tracker.shouldAutoCloseOnFinish(at: URL(string: "https://overseerr.local/login/plex/loading")))
    }

    func testHostMatchingIsCaseInsensitiveAndAllowsSubdomainsOnlyOnDotBoundary() {
        var tracker = AuthPopupTracker(
            siteHost: "Claude.AI",
            initialURL: URL(string: "https://notclaude.ai/auth")
        )

        XCTAssertTrue(tracker.hasVisitedExternalHost)
        XCTAssertTrue(tracker.shouldAutoCloseOnFinish(at: URL(string: "https://console.claude.ai/")))
    }

    func testNestedPopupWithoutSiteHostNeverAutoCloses() {
        var tracker = AuthPopupTracker(
            siteHost: nil,
            initialURL: URL(string: "https://accounts.google.com/o/oauth2/auth")
        )

        XCTAssertFalse(tracker.hasVisitedExternalHost)
        XCTAssertFalse(tracker.shouldAutoCloseOnFinish(at: URL(string: "https://app.plex.tv/auth/callback")))
    }
}
