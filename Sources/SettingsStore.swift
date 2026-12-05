import Cocoa
import ServiceManagement

extension Notification.Name {
    static let pinnedSitesChanged = Notification.Name("pinnedSitesChanged")
    static let bubbleSettingsChanged = Notification.Name("bubbleSettingsChanged")
}

class SettingsStore: ObservableObject {
    static let shared = SettingsStore()

    @Published var launchAtLogin: Bool = false {
        didSet {
            if launchAtLogin {
                try? SMAppService.mainApp.register()
            } else {
                try? SMAppService.mainApp.unregister()
            }
        }
    }

    @Published var pinnedSites: [PinnedSite] = [] {
        didSet {
            saveSites()
            // The click site was removed or became a bubble: clicks show the menu again
            if let id = menuBarClickSiteID, site(id: id)?.displayMode != .menuBar {
                menuBarClickSiteID = nil
            }
            if !suppressChangeNotification {
                NotificationCenter.default.post(name: .pinnedSitesChanged, object: nil)
            }
        }
    }

    private var suppressChangeNotification = false

    @Published var preferredBubbleEdge: BubbleEdge = .right {
        didSet {
            UserDefaults.standard.set(preferredBubbleEdge.rawValue, forKey: bubbleEdgeKey)
            NotificationCenter.default.post(name: .bubbleSettingsChanged, object: nil)
        }
    }

    @Published var showBubblePreviews: Bool = false {
        didSet {
            UserDefaults.standard.set(showBubblePreviews, forKey: bubblePreviewsKey)
            NotificationCenter.default.post(name: .bubbleSettingsChanged, object: nil)
        }
    }

    @Published var showBubbleBackground: Bool = false {
        didSet {
            UserDefaults.standard.set(showBubbleBackground, forKey: bubbleBackgroundKey)
            NotificationCenter.default.post(name: .bubbleSettingsChanged, object: nil)
        }
    }

    @Published var bubbleSize: Double = 60 {
        didSet {
            UserDefaults.standard.set(bubbleSize, forKey: bubbleSizeKey)
            NotificationCenter.default.post(name: .bubbleSettingsChanged, object: nil)
        }
    }

    /// Minutes a collapsed bubble keeps its page loaded; 0 means never unload.
    @Published var bubbleUnloadMinutes: Int = 0 {
        didSet {
            UserDefaults.standard.set(bubbleUnloadMinutes, forKey: bubbleUnloadKey)
        }
    }

    /// The menu bar site a left-click on the menu bar icon opens; nil shows the menu (`StatusItemClick`).
    @Published var menuBarClickSiteID: UUID? {
        didSet {
            UserDefaults.standard.set(menuBarClickSiteID?.uuidString, forKey: menuBarClickSiteKey)
        }
    }

    private let sitesKey = "pinnedSites"
    private let bubbleEdgeKey = "preferredBubbleEdge"
    private let bubblePreviewsKey = "showBubblePreviews"
    private let bubbleBackgroundKey = "showBubbleBackground"
    private let bubbleSizeKey = "bubbleSize"
    private let bubbleUnloadKey = "bubbleUnloadMinutes"
    private let menuBarClickSiteKey = "menuBarClickSiteID"

    private init() {
        loadSites()
        loadBubbleEdge()
        loadBubblePreviews()
        menuBarClickSiteID = UserDefaults.standard.string(forKey: menuBarClickSiteKey).flatMap(UUID.init(uuidString:))
        if UserDefaults.standard.object(forKey: bubbleBackgroundKey) != nil {
            showBubbleBackground = UserDefaults.standard.bool(forKey: bubbleBackgroundKey)
        }
        if UserDefaults.standard.object(forKey: bubbleSizeKey) != nil {
            bubbleSize = UserDefaults.standard.double(forKey: bubbleSizeKey)
        }
        bubbleUnloadMinutes = UserDefaults.standard.integer(forKey: bubbleUnloadKey)
        syncLaunchAtLoginStatus()

        if pinnedSites.isEmpty {
            pinnedSites = [
                PinnedSite(
                    name: "Claude",
                    url: "https://claude.ai",
                    shortcut: "⌘⌘⌘",
                    shortcutKeys: ShortcutKeys(modifiers: 0, keyCode: 0, isTripleTap: true, tapModifier: "command"),
                    useMobileUserAgent: false,
                    displayMode: .menuBar
                )
            ]
        }
    }

    func syncLaunchAtLoginStatus() {
        let enabled = SMAppService.mainApp.status == .enabled
        if launchAtLogin != enabled {
            launchAtLogin = enabled
        }
    }

    private func loadSites() {
        // ponytail: falls back to the pre-rename defaults domains once;
        // the didSet save then persists sites under the new bundle id
        let data = UserDefaults.standard.data(forKey: sitesKey)
            ?? UserDefaults(suiteName: "com.itsytack.app")?.data(forKey: sitesKey)
            ?? UserDefaults(suiteName: "com.pinster.app")?.data(forKey: sitesKey)
        guard let data,
              let sites = try? JSONDecoder().decode([PinnedSite].self, from: data) else {
            return
        }
        pinnedSites = sites
    }

    private func saveSites() {
        guard let data = try? JSONEncoder().encode(pinnedSites) else { return }
        UserDefaults.standard.set(data, forKey: sitesKey)
    }

    private func loadBubbleEdge() {
        if let edgeString = UserDefaults.standard.string(forKey: bubbleEdgeKey),
           let edge = BubbleEdge(rawValue: edgeString) {
            preferredBubbleEdge = edge
        }
    }

    private func loadBubblePreviews() {
        if UserDefaults.standard.object(forKey: bubblePreviewsKey) != nil {
            showBubblePreviews = UserDefaults.standard.bool(forKey: bubblePreviewsKey)
        }
    }

    /// The site as it's saved now. Menus, hotkeys and windows hold copies that go stale when
    /// geometry or zoom is saved without a change notification, so open sites through this.
    func site(id: UUID) -> PinnedSite? {
        pinnedSites.first { $0.id == id }
    }

    func updateBubblePosition(id: UUID, position: CGFloat) {
        if let index = pinnedSites.firstIndex(where: { $0.id == id }) {
            withoutChangeNotification {
                pinnedSites[index].bubblePosition = position
            }
        }
    }

    func updateBubblePlacement(id: UUID, position: CGFloat, screen: String?) {
        if let index = pinnedSites.firstIndex(where: { $0.id == id }) {
            withoutChangeNotification {
                pinnedSites[index].bubblePosition = position
                pinnedSites[index].bubbleScreen = screen
            }
        }
    }

    func updateSitePageZoom(id: UUID, zoom: Double) {
        if let index = pinnedSites.firstIndex(where: { $0.id == id }) {
            withoutChangeNotification {
                pinnedSites[index].pageZoom = PageZoom.stored(zoom)
            }
        }
    }

    func addSite(_ site: PinnedSite) {
        pinnedSites.append(site)
    }

    func removeSite(id: UUID) {
        pinnedSites.removeAll { $0.id == id }
    }

    func updateSite(_ site: PinnedSite) {
        if let index = pinnedSites.firstIndex(where: { $0.id == site.id }) {
            pinnedSites[index] = site
        }
    }

    func updateSiteUserAgent(id: UUID, useMobile: Bool) {
        if let index = pinnedSites.firstIndex(where: { $0.id == id }) {
            withoutChangeNotification {
                pinnedSites[index].useMobileUserAgent = useMobile
            }
        }
    }

    func updateSiteSize(id: UUID, size: NSSize) {
        if let index = pinnedSites.firstIndex(where: { $0.id == id }) {
            withoutChangeNotification {
                pinnedSites[index].windowWidth = size.width
                pinnedSites[index].windowHeight = size.height
            }
        }
    }

    // Geometry updates fire on every mouse tick during drags and resizes;
    // posting pinnedSitesChanged for them would rebuild menus, re-register
    // hotkeys, and reposition bubbles mid-gesture.
    private func withoutChangeNotification(_ mutate: () -> Void) {
        suppressChangeNotification = true
        mutate()
        suppressChangeNotification = false
    }
}
