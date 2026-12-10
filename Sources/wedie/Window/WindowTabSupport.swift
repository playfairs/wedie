import AppKit

final class WindowTabSupport: NSObject, NSApplicationDelegate {
    private struct PendingTab {
        let anchor: NSWindow
        let existingWindows: Set<ObjectIdentifier>
    }

    private var pendingTabs: [PendingTab] = []
    private var tabObservation: NSObjectProtocol?

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard
            let iconURL = Bundle.main.url(forResource: "wedie", withExtension: "icns"),
            let icon = NSImage(contentsOf: iconURL)
        else {
            NSLog("wedie: unable to load bundled application icon")
            return
        }

        NSApp.applicationIconImage = icon
    }

    func openNewTab(createDocument: () -> Void) {
        guard let anchor = NSApp.keyWindow ?? NSApp.mainWindow ?? NSApp.windows.first(where: \.isVisible) else {
            createDocument()
            return
        }

        pendingTabs.append(
            PendingTab(
                anchor: anchor,
                existingWindows: Set(NSApp.windows.map { ObjectIdentifier($0) })
            )
        )

        if tabObservation == nil {
            tabObservation = NotificationCenter.default.addObserver(
                forName: NSWindow.didBecomeKeyNotification,
                object: nil,
                queue: .main
            ) { [weak self] notification in
                self?.windowDidBecomeKey(notification)
            }
        }

        createDocument()
    }

    private func windowDidBecomeKey(_ notification: Notification) {
        guard
            let window = notification.object as? NSWindow,
            let index = pendingTabs.firstIndex(where: {
                !$0.existingWindows.contains(ObjectIdentifier(window))
            })
        else {
            return
        }

        let pendingTab = pendingTabs.remove(at: index)
        if pendingTab.anchor !== window, pendingTab.anchor.tabGroup?.windows.contains(window) != true {
            window.tabbingIdentifier = pendingTab.anchor.tabbingIdentifier
            pendingTab.anchor.addTabbedWindow(window, ordered: .above)
        }

        if pendingTabs.isEmpty, let tabObservation {
            NotificationCenter.default.removeObserver(tabObservation)
            self.tabObservation = nil
        }
    }
}
