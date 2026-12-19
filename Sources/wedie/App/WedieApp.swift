import SwiftUI
import wedieMode
import wedieModeUI

@main
struct WedieApp: App {
    @NSApplicationDelegateAdaptor(WindowTabSupport.self) private var windowTabSupport

    init() {
        SharedEditorSettings.migrateLegacyPreferences()
    }

    var body: some Scene {
        DocumentGroup(newDocument: DocumentDefaults.makeDocument()) { configuration in
            EditorView(document: configuration.$document)
        }
        .defaultSize(width: 720, height: 540)
        .commands {
            WedieCommands(windowTabSupport: windowTabSupport)
            AppModeCommands(currentMode: .wedie)
        }
    }
}
