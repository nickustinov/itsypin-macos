# Changelog

## 2.2.0 – 2026-12-12

### New

- In-app updates via Sparkle: automatic update checks (toggleable in Settings) and "Check for updates..." in the menu bar and Settings (#15, thanks @KiarashS)

### Changed

- Version 2.2.0, build 22001
- Added "More by Itsyapps" links to Itsyhome and Itsytv in Settings

## 2.1.1 – 2026-12-08

### Fixed

- Sign-in popups that start on the pinned site's own domain before redirecting to an external provider (such as Overseerr's Plex login) no longer close immediately on load. Auto-closing on return to the site now only triggers after the popup has actually visited an external host (#14, thanks @x5nder)
- Nested sign-in popups (such as Plex → Google/Apple) stay open alongside their parent popup instead of replacing it, popup window titles update on navigation, and bubbles won't auto-unload while a sign-in popup is open

### Changed

- Version 2.1.1, build 21101

## 2.1.0 – 2026-12-05

### New

- Reload and zoom: Reload, Zoom In, Zoom Out and Actual Size in the right-click menu, with ⌘R, ⌘+, ⌘− and ⌘0, plus ⌘[ and ⌘] for back and forward. Zoom is remembered per site (#9, thanks @zhiyozhao)
- Bubbles stay on their own screen instead of following the active one: drag a bubble to another display and it stays, opens and reveals its hot corner there. If that display is disconnected, the bubble moves to the main display and goes back when it's reconnected (#10, thanks @zhiyozhao)
- One-click site: set "Clicking the menu bar icon" in Settings to open a site straight away, and right-click the icon for the menu (#12, thanks @vdswouter)

### Fixed

- Menu bar popups open at the size you last gave them again. Since 2.0.0 they reopened at the old size until Itsypin was restarted, unless opened with a triple-tap shortcut (#11, thanks @SebastianAigner)
- Input method candidates (Chinese, Japanese and others) show above the menu bar popup instead of behind it (#13, thanks @Yiipu)

### Changed

- Version 2.1.0, build 21001
- Logic tests (`itsypinTests`) for zoom steps, bubble screens and placement, menu bar clicks and loading saved sites

## 2.0.0 – 2026-07-02

Pinster is now **Itsypin** – new name, new bundle id (`com.itsypin.app`), same app. Settings from previous Pinster installs migrate automatically.

### New

- Pages keep their state between opens – one webview per menu bar site instead of a shared one
- Native file uploads (`<input type="file">` opens the system file picker)
- Native `alert()`, `confirm()`, and `prompt()` dialogs
- Hot corner reveal for floating bubbles – hide a bubble entirely and open it by moving the cursor into a screen corner
- Auto-unload collapsed bubble pages after configurable inactivity (never/5/10/30 minutes)
- Bubble size slider (40–100 px)
- Optional bubble background – icon-only by default, with the icon flush to the screen edge and rounded corners
- Per-site custom icons, used in both bubbles and the menu bar
- Mobile/desktop user agent toggle in the bubble title bar
- Right-click context menu: back/forward, open link in browser, open page in browser
- App Store build support – sandboxed entitlements and a separate `itsypin-appstore` scheme

### Fixed

- Bubble favicons: the page's real favicon replaces the guessed one after first expand, and a letter badge appears when no favicon can be fetched, so bubbles are never blank
- Switching between two pinned sites on the same host now loads the right page
- Editing a site's URL or user agent applies immediately instead of requiring a relaunch
- Sign-in popups activate the app so password managers can offer autofill
- Sign-in popups close automatically when returning to any site's domain (was hardcoded to Claude)
- Resizing or dragging no longer rebuilds menus, hotkeys, and bubbles on every mouse tick
- App Transport Security exception narrowed to web content only

### Changed

- Default site is Claude in the menu bar on triple-tap Command (⌘⌘⌘); the ChatGPT bubble default is gone
- Version 2.0.0, build 20001
- Project generated with XcodeGen from `project.yml`; Swift Package Manager setup removed
- Removed private API usage (`_setPreventsActivation:`)
- App icon moved into an asset catalog

## 1.2.2 and earlier

See the [release history](https://github.com/nickustinov/itsypin-macos/releases) from the Pinster era.
