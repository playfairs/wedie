import AppKit
import SwiftUI

struct WedieCommands: Commands {
    let windowTabSupport: WindowTabSupport
    @Environment(\.newDocument) private var newDocument

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("New Window") {
                newDocument(DocumentDefaults.makeDocument())
            }
            .keyboardShortcut("n", modifiers: .command)

            Button("New Tab") {
                windowTabSupport.openNewTab {
                    newDocument(DocumentDefaults.makeDocument())
                }
            }
            .keyboardShortcut("t", modifiers: .command)
        }
    }
}
