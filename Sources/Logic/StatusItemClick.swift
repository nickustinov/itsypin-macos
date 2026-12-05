import Foundation

/// What a click on the menu bar icon does. With a click site set, a left-click opens it and a
/// right-click (or Control-click) shows the menu; without one, every click shows the menu.
enum StatusItemClick: Equatable {
    case openSite(UUID)
    case showMenu

    static func resolve(isRightClick: Bool, isControlHeld: Bool, clickSiteID: UUID?, sites: [PinnedSite]) -> StatusItemClick {
        guard !isRightClick, !isControlHeld,
              let clickSiteID,
              let site = sites.first(where: { $0.id == clickSiteID }),
              site.displayMode == .menuBar else {
            return .showMenu
        }
        return .openSite(site.id)
    }
}
