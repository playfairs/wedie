import SwiftUI
import wedieMode
import wedieModeUI

@main
struct WeDieAgainApp: App {
    @NSApplicationDelegateAdaptor(WeDieAgainAppDelegate.self)
    private var appDelegate

    init() {
        SharedEditorSettings.migrateLegacyPreferences()
    }

    var body: some Scene {
        WindowGroup("WeDie (Again)", id: "code-editor") {
            CodeWorkspaceView()
        }
        .defaultSize(width: 860, height: 620)
        .commands {
            AppModeCommands(currentMode: .wedieagain)
            WeDieAgainCommands()
        }
    }
}
