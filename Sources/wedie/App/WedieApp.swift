import SwiftUI

@main
struct WedieApp: App {
    @NSApplicationDelegateAdaptor(WindowTabSupport.self) private var windowTabSupport

    var body: some Scene {
        DocumentGroup(newDocument: DocumentDefaults.makeDocument()) { configuration in
            EditorView(document: configuration.$document)
        }
        .defaultSize(width: 720, height: 540)
        .commands {
            WedieCommands(windowTabSupport: windowTabSupport)
        }

        Settings {
            SettingsView()
        }
    }
}
