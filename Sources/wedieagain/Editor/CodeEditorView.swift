import AppKit
import SwiftUI
import wedieModeUI

struct CodeEditorView: View {
    let documentID: UUID
    @Binding var source: String
    @Binding var languageOverride: CodeLanguage?
    @Binding var selectedRange: NSRange
    @Binding var scrollFraction: CGFloat
    let fileURL: URL?
    let workspace: CodeWorkspaceModel
    @AppStorage(CodeEditorConfiguration.fontSizeKey)
    private var fontSize = CodeEditorConfiguration.defaultFontSize
    @AppStorage(CodeEditorConfiguration.tabWidthKey)
    private var tabWidth = CodeEditorConfiguration.defaultTabWidth
    @AppStorage(CodeEditorConfiguration.hideStatusBarKey)
    private var hideStatusBar = false
    @AppStorage(CodeEditorConfiguration.themeKey)
    private var themeName = SharedEditorSettings.defaultTheme
    @AppStorage(CodeEditorConfiguration.showExplorerKey)
    private var showExplorer = true
    @AppStorage(CodeEditorConfiguration.useSpacesForTabsKey)
    private var useSpacesForTabs = true
    @AppStorage(CodeEditorConfiguration.autoIndentKey)
    private var autoIndent = true
    @State private var cursorPosition = CodeCursorPosition()
    @State private var viewportFraction: CGFloat = 1
    @State private var requestedScrollFraction: CGFloat?

    private var theme: CodeEditorTheme {
        CodeEditorTheme(rawValue: themeName) ?? .rosePine
    }

    private var language: CodeLanguage {
        languageOverride ?? CodeLanguage(fileExtension: fileURL?.pathExtension)
    }

    var body: some View {
        HStack(spacing: 0) {
            if showExplorer {
                WorkspaceExplorerView(
                    activeFile: fileURL,
                    palette: theme.palette,
                    workspace: workspace
                )
                .frame(width: 248)

                Rectangle()
                    .fill(Color(nsColor: theme.palette.separator))
                    .frame(width: 1)
            }

            VStack(spacing: 0) {
                CodeTabBar(workspace: workspace)

                HStack(spacing: 0) {
                    CodeEditorTextView(
                        documentID: documentID,
                        source: $source,
                        cursorPosition: $cursorPosition,
                        selectedRange: $selectedRange,
                        scrollFraction: $scrollFraction,
                        viewportFraction: $viewportFraction,
                        requestedScrollFraction: $requestedScrollFraction,
                        language: language,
                        fontSize: CGFloat(fontSize),
                        tabWidth: tabWidth,
                        theme: theme,
                        useSpacesForTabs: useSpacesForTabs,
                        autoIndent: autoIndent
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                    Rectangle()
                        .fill(Color(nsColor: theme.palette.separator))
                        .frame(width: 1)

                    CodeMinimapView(
                        source: source,
                        language: language,
                        palette: theme.palette,
                        scrollFraction: $scrollFraction,
                        viewportFraction: $viewportFraction,
                        requestedScrollFraction: $requestedScrollFraction
                    )
                    .frame(width: 104)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                if !hideStatusBar {
                    HStack(spacing: 12) {
                        Menu {
                            Button("Automatic") {
                                languageOverride = nil
                            }
                            Divider()
                            ForEach(CodeLanguage.allCases) { option in
                                Button {
                                    languageOverride = option
                                } label: {
                                    if option == language {
                                        Label(option.rawValue, systemImage: "checkmark")
                                    } else {
                                        Text(option.rawValue)
                                    }
                                }
                            }
                        } label: {
                            Text(language.rawValue)
                        }
                        .menuStyle(.borderlessButton)
                        .fixedSize()
                        Spacer()
                        Text("Ln \(cursorPosition.line), Col \(cursorPosition.column)")
                        Text("\(LineCounter.count(in: source)) lines")
                    }
                    .font(.system(size: 11))
                    .foregroundStyle(Color(nsColor: theme.palette.muted))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color(nsColor: theme.palette.sidebar))
                    .overlay(alignment: .top) {
                        Rectangle()
                            .fill(Color(nsColor: theme.palette.separator))
                            .frame(height: 1)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Color(nsColor: theme.palette.background))
        .overlay(alignment: .topLeading) {
            SharedWindowTitlebarConfigurator()
        }
        .overlay(alignment: .topLeading) {
            CodeEditorWindowTitle(
                title: fileURL.map { "\($0.lastPathComponent) — WeDie (Again)" } ?? "WeDie (Again)"
            )
            .frame(width: 0, height: 0)
            .allowsHitTesting(false)
        }
        .preferredColorScheme(theme.colorScheme)
    }
}

struct CodeCursorPosition: Equatable {
    var line = 1
    var column = 1

    init(utf16Location: Int = 0, in source: String = "") {
        let text = source as NSString
        let location = min(max(utf16Location, 0), text.length)
        let prefix = text.substring(to: location)
        line = prefix.reduce(into: 1) { count, character in
            if character == "\n" {
                count += 1
            }
        }
        column = (prefix.components(separatedBy: "\n").last ?? "").count + 1
    }
}

enum LineCounter {
    static func count(in source: String) -> Int {
        source.reduce(into: 1) { count, character in
            if character == "\n" {
                count += 1
            }
        }
    }
}

private struct CodeEditorWindowTitle: NSViewRepresentable {
    let title: String

    func makeNSView(context: Context) -> TitleView {
        let view = TitleView()
        view.title = title
        return view
    }

    func updateNSView(_ view: TitleView, context: Context) {
        view.title = title
        view.updateWindowTitle()
    }

    final class TitleView: NSView {
        var title = "WeDie (Again)" {
            didSet {
                updateWindowTitle()
            }
        }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            updateWindowTitle()
            DispatchQueue.main.async {
                NSApp.mainMenu?.items.first?.title = "WeDie (Again)"
            }
        }

        func updateWindowTitle() {
            window?.title = title
        }
    }
}
