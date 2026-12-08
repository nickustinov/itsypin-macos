import Foundation

/// Tracks a sign-in popup's navigations so it only auto-closes when it returns to the
/// pinned site's domain after visiting an external host.
///
/// Popups that open on the pinned site first (e.g. Overseerr's `/login/plex/loading`
/// placeholder before redirecting to `app.plex.tv`) or stay on the site's domain must
/// not close on their initial load.
struct AuthPopupTracker: Equatable {
    let siteHost: String?
    private(set) var hasVisitedExternalHost = false

    init(siteHost: String?, initialURL: URL? = nil) {
        self.siteHost = Self.normalizedHost(siteHost)
        if let initialURL {
            recordNavigation(to: initialURL)
        }
    }

    /// Records a main-frame navigation or redirect so an external hop that redirects
    /// straight back via HTTP 302 still counts as having left the site.
    mutating func recordNavigation(to url: URL?) {
        guard let host = Self.normalizedHost(url?.host),
              let siteHost else {
            return
        }
        if !Self.isSiteHost(host, matching: siteHost) {
            hasVisitedExternalHost = true
        }
    }

    /// Returns `true` when the popup finished loading back on the pinned site's domain
    /// after having visited an external host.
    mutating func shouldAutoCloseOnFinish(at url: URL?) -> Bool {
        guard let host = Self.normalizedHost(url?.host),
              let siteHost else {
            return false
        }
        if Self.isSiteHost(host, matching: siteHost) {
            return hasVisitedExternalHost
        }
        hasVisitedExternalHost = true
        return false
    }

    static func isSiteHost(_ host: String, matching siteHost: String) -> Bool {
        host == siteHost || host.hasSuffix(".\(siteHost)")
    }

    private static func normalizedHost(_ host: String?) -> String? {
        guard let host = host?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
              !host.isEmpty else {
            return nil
        }
        return host
    }
}
