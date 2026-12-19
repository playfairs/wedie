import AppKit
import wedieModeUI

final class WindowTabSupport: NSObject, NSApplicationDelegate {
    private struct PendingTab {
        let anchor: NSWindow
        let existingWindows: Set<ObjectIdentifier>
        let closeAnchorWhenAttached: Bool
    }

    private var pendingTabs: [PendingTab] = []
    private var tabObservation: NSObjectProtocol?
    private var closeShortcutMonitor: Any?

    func applicationDidFinishLaunching(_ notification: Notification) {
        closeShortcutMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard
                UserDefaults.standard.bool(forKey: SharedEditorSettings.hideTitlebarKey),
                !(NSApp.keyWindow is NSPanel),
                event.charactersIgnoringModifiers?.lowercased() == "w",
                event.modifierFlags.intersection(.deviceIndependentFlagsMask) == .command
            else {
                return event
            }

            self?.closeActiveDocumentWindow()
            return nil
        }

        guard
            let iconURL = Bundle.main.url(forResource: "wedie", withExtension: "icns"),
            let icon = NSImage(contentsOf: iconURL)
        else {
            NSLog("wedie: unable to load bundled application icon")
            return
        }

        NSApp.applicationIconImage = icon
    }

    deinit {
        if let closeShortcutMonitor {
            NSEvent.removeMonitor(closeShortcutMonitor)
        }
    }

    func openNewTab(createDocument: () -> Void) {
        guard let anchor = NSApp.keyWindow ?? NSApp.mainWindow ?? NSApp.windows.first(where: \.isVisible) else {
            createDocument()
            return
        }

        queueTab(anchor: anchor, closeAnchorWhenAttached: false)
        createDocument()
    }

    func openDocumentInCurrentWindow(openDocument: @escaping () async throws -> Void) {
        guard let anchor = NSApp.keyWindow ?? NSApp.mainWindow ?? NSApp.windows.first(where: \.isVisible) else {
            Task {
                do {
                    try await openDocument()
                } catch {
                    await MainActor.run {
                        _ = NSApp.presentError(error)
                    }
                }
            }
            return
        }

        queueTab(anchor: anchor, closeAnchorWhenAttached: true)
        Task {
            do {
                try await openDocument()
                await MainActor.run {
                    finishOpeningDocument(for: anchor)
                }
            } catch {
                await MainActor.run {
                    cancelPendingTab(for: anchor)
                    _ = NSApp.presentError(error)
                }
            }
        }
    }

    private func queueTab(anchor: NSWindow, closeAnchorWhenAttached: Bool) {
        pendingTabs.append(
            PendingTab(
                anchor: anchor,
                existingWindows: Set(NSApp.windows.map { ObjectIdentifier($0) }),
                closeAnchorWhenAttached: closeAnchorWhenAttached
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
    }

    private func windowDidBecomeKey(_ notification: Notification) {
        guard
            let window = notification.object as? NSWindow,
            let index = pendingTabs.firstIndex(where: {
                !$0.closeAnchorWhenAttached &&
                    !$0.existingWindows.contains(ObjectIdentifier(window))
            })
        else {
            return
        }

        let pendingTab = pendingTabs.remove(at: index)
        attach(window, for: pendingTab)
        removeTabObservationIfIdle()
    }

    private func attach(_ window: NSWindow, for pendingTab: PendingTab) {
        let anchor = pendingTab.anchor
        let canJoinNativeTabs =
            anchor.styleMask.contains(.titled) && window.styleMask.contains(.titled)

        if anchor !== window, canJoinNativeTabs, anchor.tabGroup?.windows.contains(window) != true {
            window.tabbingIdentifier = anchor.tabbingIdentifier
            anchor.addTabbedWindow(window, ordered: .above)
        } else if pendingTab.closeAnchorWhenAttached, !canJoinNativeTabs {
            window.setFrame(anchor.frame, display: true)
        }

        if pendingTab.closeAnchorWhenAttached {
            anchor.close()
            window.makeKeyAndOrderFront(nil)
        }
    }

    private func closeActiveDocumentWindow() {
        let window = [NSApp.keyWindow, NSApp.mainWindow]
            .compactMap { $0 }
            .first(where: { $0.isVisible && !($0 is NSPanel) })
            ?? NSApp.windows.first(where: { $0.isVisible && !($0 is NSPanel) })

        guard let window, window.styleMask.contains(.closable) else {
            return
        }

        window.close()
    }

    private func cancelPendingTab(for anchor: NSWindow) {
        pendingTabs.removeAll { $0.anchor === anchor && $0.closeAnchorWhenAttached }
        removeTabObservationIfIdle()
    }

    private func finishOpeningDocument(for anchor: NSWindow) {
        guard let index = pendingTabs.firstIndex(where: {
            $0.anchor === anchor && $0.closeAnchorWhenAttached
        }) else {
            return
        }

        let pendingTab = pendingTabs.remove(at: index)
        guard let window = NSApp.windows.first(where: {
            !pendingTab.existingWindows.contains(ObjectIdentifier($0)) && $0.isVisible
        }) else {
            removeTabObservationIfIdle()
            return
        }

        attach(window, for: pendingTab)
        removeTabObservationIfIdle()
    }

    private func removeTabObservationIfIdle() {
        guard pendingTabs.isEmpty, let tabObservation else {
            return
        }

        NotificationCenter.default.removeObserver(tabObservation)
        self.tabObservation = nil
    }
}
