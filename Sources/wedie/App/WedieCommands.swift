import AppKit
import SwiftUI
import wedieModeUI

struct WedieCommands: Commands {
    let windowTabSupport: WindowTabSupport
    @Environment(\.newDocument) private var newDocument
    @Environment(\.openDocument) private var openDocument
    @AppStorage(SharedEditorSettings.themeKey)
    private var themeName = SharedEditorSettings.defaultTheme
    @AppStorage("editorFontSize") private var editorFontSize = 14.0
    @AppStorage(SharedEditorSettings.hideStatusBarKey) private var hideStatusBar = false
    @AppStorage("compactEditorSpacing") private var compactEditorSpacing = false
    @AppStorage(SharedEditorSettings.hideTitlebarKey)
    private var hideTitlebarAndTrafficLights = false
    @AppStorage(DocumentDefaults.encodingKey)
    private var defaultEncoding = DocumentEncoding.utf8.rawValue
    @AppStorage(DocumentDefaults.lineEndingKey)
    private var defaultLineEnding = LineEnding.lf.rawValue

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("New Window") {
                newDocument(DocumentDefaults.makeDocument())
            }
            .keyboardShortcut("n", modifiers: .command)

            Button(hideTitlebarAndTrafficLights ? "New Window" : "New Tab") {
                if hideTitlebarAndTrafficLights {
                    newDocument(DocumentDefaults.makeDocument())
                } else {
                    windowTabSupport.openNewTab {
                        newDocument(DocumentDefaults.makeDocument())
                    }
                }
            }
            .keyboardShortcut("t", modifiers: .command)
        }

        CommandGroup(before: .newItem) {
            Button("Open File…", systemImage: "doc.open") {
                openFile()
            }
            .keyboardShortcut("o", modifiers: .command)
        }

        CommandMenu("Theme") {
            ForEach(EditorTheme.allCases) { theme in
                Button {
                    themeName = theme.rawValue
                } label: {
                    if themeName == theme.rawValue {
                        Label(theme.title, systemImage: "checkmark")
                    } else {
                        Text(theme.title)
                    }
                }
            }
        }

        CommandMenu("Appearance") {
            Button("Increase Text Size") {
                editorFontSize = min(editorFontSize + 1, 28)
            }
            .keyboardShortcut("+", modifiers: .command)

            Button("Decrease Text Size") {
                editorFontSize = max(editorFontSize - 1, 12)
            }
            .keyboardShortcut("-", modifiers: .command)

            Button("Reset Text Size") {
                editorFontSize = 14
            }

            Divider()

            Toggle("Hide Status Bar", isOn: $hideStatusBar)
            Toggle("Compact Editor Spacing", isOn: $compactEditorSpacing)
            Toggle("Hide Title Bar and Traffic Lights", isOn: $hideTitlebarAndTrafficLights)
        }

        CommandMenu("New Documents") {
            Menu("Encoding") {
                ForEach(DocumentEncoding.allCases) { encoding in
                    Button {
                        defaultEncoding = encoding.rawValue
                    } label: {
                        if defaultEncoding == encoding.rawValue {
                            Label(encoding.name, systemImage: "checkmark")
                        } else {
                            Text(encoding.name)
                        }
                    }

                }
            }

            Menu("Line Endings") {
                ForEach(LineEnding.allCases) { lineEnding in
                    Button {
                        defaultLineEnding = lineEnding.rawValue
                    } label: {
                        if defaultLineEnding == lineEnding.rawValue {
                            Label(lineEnding.name, systemImage: "checkmark")
                        } else {
                            Text(lineEnding.name)
                        }
                    }
                }
            }
        }

        if !hideTitlebarAndTrafficLights {
            CommandMenu("Tabs") {
                Button("Previous Tab") {
                    NSApp.keyWindow?.selectPreviousTab(nil)
                }
                .keyboardShortcut("[", modifiers: [.command, .shift])

                Button("Next Tab") {
                    NSApp.keyWindow?.selectNextTab(nil)
                }
                .keyboardShortcut("]", modifiers: [.command, .shift])
            }
        }
    }

    private func openFile() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = WedieDocument.readableContentTypes
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false

        panel.begin { response in
            guard response == .OK, let url = panel.url else {
                return
            }

            windowTabSupport.openDocumentInCurrentWindow {
                try await openDocument(at: url)
            }
        }
    }
}
