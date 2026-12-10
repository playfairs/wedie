import AppKit
import ObjectiveC.runtime
import SwiftUI

struct WindowTitlebarConfigurator: NSViewRepresentable {
    @AppStorage("hideTitlebarAndTrafficLights")
    private var hideTitlebarAndTrafficLights = false

    func makeNSView(context: Context) -> TitlebarConfigurationView {
        TitlebarConfigurationView()
    }

    func updateNSView(_ nsView: TitlebarConfigurationView, context: Context) {
        nsView.hideTitlebarAndTrafficLights = hideTitlebarAndTrafficLights
    }
}

final class TitlebarConfigurationView: NSView {
    private weak var configuredWindow: NSWindow?
    private var originalFullSizeContentView = false
    private var originalTitlebarAppearsTransparent = false
    private var originalTitleVisibility = NSWindow.TitleVisibility.visible
    private var originalMovableByWindowBackground = false
    private var originalTitled = true
    private var windowObserver: NSObjectProtocol?

    var hideTitlebarAndTrafficLights = false {
        didSet {
            updateWindowAppearance()
        }
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if let windowObserver {
            NotificationCenter.default.removeObserver(windowObserver)
            self.windowObserver = nil
        }

        if let window {
            windowObserver = NotificationCenter.default.addObserver(
                forName: NSWindow.didBecomeKeyNotification,
                object: window,
                queue: .main
            ) { [weak self] _ in
                DispatchQueue.main.async {
                    self?.updateWindowAppearance()
                }
            }
        }
        updateWindowAppearance()
    }

    deinit {
        if let windowObserver {
            NotificationCenter.default.removeObserver(windowObserver)
        }
    }

    private func updateWindowAppearance() {
        guard let window else {
            return
        }

        if configuredWindow !== window {
            configuredWindow = window
            originalFullSizeContentView = window.styleMask.contains(.fullSizeContentView)
            originalTitlebarAppearsTransparent = window.titlebarAppearsTransparent
            originalTitleVisibility = window.titleVisibility
            originalMovableByWindowBackground = window.isMovableByWindowBackground
            originalTitled = window.styleMask.contains(.titled)
        }

        var styleMask = window.styleMask
        if hideTitlebarAndTrafficLights {
            _ = BorderlessWindowSupport.install
            window.tabGroup?.removeWindow(window)
            styleMask.remove(.titled)
            styleMask.remove(.fullSizeContentView)
        } else {
            if originalTitled {
                styleMask.insert(.titled)
            } else {
                styleMask.remove(.titled)
            }
            if originalFullSizeContentView {
                styleMask.insert(.fullSizeContentView)
            } else {
                styleMask.remove(.fullSizeContentView)
            }
        }
        if window.styleMask != styleMask {
            window.styleMask = styleMask
        }
        window.titleVisibility = hideTitlebarAndTrafficLights ? .hidden : originalTitleVisibility
        window.titlebarAppearsTransparent = hideTitlebarAndTrafficLights || originalTitlebarAppearsTransparent
        window.isMovableByWindowBackground = hideTitlebarAndTrafficLights || originalMovableByWindowBackground

        for button in [NSWindow.ButtonType.closeButton, .miniaturizeButton, .zoomButton] {
            window.standardWindowButton(button)?.isHidden = hideTitlebarAndTrafficLights
        }
    }
}

private enum BorderlessWindowSupport {
    static let install: Void = {
        exchange(
            #selector(getter: NSWindow.canBecomeKey),
            #selector(NSWindow.wedieCanBecomeKeyWindow)
        )
        exchange(
            #selector(getter: NSWindow.canBecomeMain),
            #selector(NSWindow.wedieCanBecomeMainWindow)
        )
    }()

    private static func exchange(_ original: Selector, _ replacement: Selector) {
        guard
            let originalMethod = class_getInstanceMethod(NSWindow.self, original),
            let replacementMethod = class_getInstanceMethod(NSWindow.self, replacement)
        else {
            preconditionFailure("Unable to configure key-capable borderless windows")
        }

        method_exchangeImplementations(originalMethod, replacementMethod)
    }
}

private extension NSWindow {
    @objc dynamic func wedieCanBecomeKeyWindow() -> Bool {
        !styleMask.contains(.titled) || wedieCanBecomeKeyWindow()
    }

    @objc dynamic func wedieCanBecomeMainWindow() -> Bool {
        !styleMask.contains(.titled) || wedieCanBecomeMainWindow()
    }
}
