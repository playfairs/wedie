import SwiftUI
import wedieModeUI

struct WeDieAgainCommands: Commands {
    @Environment(\.openWindow) private var openWindow
    @FocusedValue(\.codeWorkspace) private var workspace
    @AppStorage(CodeEditorConfiguration.autoSaveKey)
    private var autoSaveEnabled = true
    @AppStorage(CodeEditorConfiguration.themeKey)
    private var themeName = SharedEditorSettings.defaultTheme
    @AppStorage(CodeEditorConfiguration.fontSizeKey)
    private var fontSize = CodeEditorConfiguration.defaultFontSize
    @AppStorage(CodeEditorConfiguration.tabWidthKey)
    private var tabWidth = CodeEditorConfiguration.defaultTabWidth
    @AppStorage(CodeEditorConfiguration.hideStatusBarKey)
    private var hideStatusBar = false
    @AppStorage(CodeEditorConfiguration.hideTitlebarKey)
    private var hideTitlebar = false
    @AppStorage(CodeEditorConfiguration.showExplorerKey)
    private var showExplorer = true
    @AppStorage(CodeEditorConfiguration.showHiddenFilesKey)
    private var showHiddenFiles = false
    @AppStorage(CodeEditorConfiguration.useSpacesForTabsKey)
    private var useSpacesForTabs = true
    @AppStorage(CodeEditorConfiguration.autoIndentKey)
    private var autoIndent = true

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("New Window") {
                openWindow(id: "code-editor")
            }
            .keyboardShortcut("n", modifiers: .command)

            Button("New Tab") {
                Task { @MainActor in
                    workspace?.newTab()
                }
            }
            .keyboardShortcut("t", modifiers: .command)
            .disabled(workspace == nil)

            Divider()

            Button("Open...") {
                Task { @MainActor in
                    workspace?.openFilesPanel()
                }
            }
            .keyboardShortcut("o", modifiers: .command)
            .disabled(workspace == nil)

            Button("Open Folder...") {
                Task { @MainActor in
                    workspace?.openFolderPanel()
                }
            }
            .disabled(workspace == nil)
        }

        CommandGroup(replacing: .saveItem) {
            Button("Save") {
                Task { @MainActor in
                    workspace?.saveActive()
                }
            }
            .keyboardShortcut("s", modifiers: .command)
            .disabled(workspace == nil)

            Button("Save As...") {
                Task { @MainActor in
                    workspace?.saveAsActive()
                }
            }
            .keyboardShortcut("s", modifiers: [.command, .shift])
            .disabled(workspace == nil)

            Button("Save All") {
                Task { @MainActor in
                    workspace?.saveAllModified()
                }
            }
            .disabled(workspace == nil)

            Divider()

            Toggle("Auto Save Every 5 Seconds", isOn: $autoSaveEnabled)

            Divider()

            Button("Close Tab") {
                Task { @MainActor in
                    if let id = workspace?.selectedTabID {
                        workspace?.closeTab(id)
                    }
                }
            }
            .keyboardShortcut("w", modifiers: .command)
            .disabled(workspace == nil)
        }

        CommandMenu("Editor") {
            Menu("Theme") {
                ForEach(CodeEditorTheme.allCases) { option in
                    Button {
                        themeName = option.rawValue
                    } label: {
                        if themeName == option.rawValue {
                            Label(option.title, systemImage: "checkmark")
                        } else {
                            Text(option.title)
                        }
                    }
                }
            }

            Button("Increase Text Size") {
                fontSize = min(fontSize + 1, 28)
            }
            .keyboardShortcut("+", modifiers: .command)

            Button("Decrease Text Size") {
                fontSize = max(fontSize - 1, 10)
            }
            .keyboardShortcut("-", modifiers: .command)

            Button("Reset Text Size") {
                fontSize = CodeEditorConfiguration.defaultFontSize
            }

            Divider()

            Menu("Indentation Width") {
                ForEach([2, 4, 8], id: \.self) { width in
                    Button {
                        tabWidth = width
                    } label: {
                        if tabWidth == width {
                            Label("\(width) spaces", systemImage: "checkmark")
                        } else {
                            Text("\(width) spaces")
                        }
                    }
                }
            }

            Toggle("Hide Status Bar", isOn: $hideStatusBar)
            Toggle("Hide Title Bar and Traffic Lights", isOn: $hideTitlebar)

            Divider()

            Toggle("Show Project Explorer", isOn: $showExplorer)
                .keyboardShortcut("e", modifiers: [.command, .shift])

            Toggle("Show Hidden Files", isOn: $showHiddenFiles)
            Toggle("Use Spaces for Tabs", isOn: $useSpacesForTabs)
            Toggle("Automatically Indent New Lines", isOn: $autoIndent)
        }
    }
}
