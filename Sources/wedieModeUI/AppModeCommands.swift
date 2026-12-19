import AppKit
import SwiftUI
import wedieMode

public struct AppModeCommands: Commands {
    private let currentMode: AppMode

    public init(currentMode: AppMode) {
        self.currentMode = currentMode
    }

    public var body: some Commands {
        CommandMenu("Application Mode") {
            ForEach(AppMode.allCases) { mode in
                Button {
                    AppModeSwitcher.switchTo(mode)
                } label: {
                    if mode == currentMode {
                        Label(mode.title, systemImage: "checkmark")
                    } else {
                        Text(mode.title)
                    }
                }
                .disabled(mode == currentMode)
            }
        }
    }
}

private enum AppModeSwitcher {
    static func switchTo(_ mode: AppMode) {
        let previousMode = AppMode.selected
        guard mode != previousMode else {
            return
        }

        UserDefaults.standard.set(mode.rawValue, forKey: AppMode.preferenceKey)
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/open")
        process.arguments = [
            "-n",
            Bundle.main.bundleURL.path,
            "--args",
            "--wedie-mode=\(mode.rawValue)"
        ]

        do {
            try process.run()
            NSApp.terminate(nil)
        } catch {
            UserDefaults.standard.set(previousMode.rawValue, forKey: AppMode.preferenceKey)
            NSApp.presentError(error)
        }
    }
}
