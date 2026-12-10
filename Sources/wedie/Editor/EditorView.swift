import SwiftUI

struct EditorView: View {
    @Binding var document: WedieDocument
    @AppStorage("editorTheme") private var themeName = EditorTheme.rosePine.rawValue
    @AppStorage("editorFontSize") private var editorFontSize = 14.0
    @AppStorage("hideStatusBar") private var hideStatusBar = false
    @AppStorage("compactEditorSpacing") private var compactEditorSpacing = false
    @AppStorage("hideTitlebarAndTrafficLights")
    private var hideTitlebarAndTrafficLights = false
    @State private var cursorPosition = EditorCursorPosition()

    private var theme: EditorTheme {
        EditorTheme(rawValue: themeName) ?? .rosePine
    }

    var body: some View {
        VStack(spacing: 0) {
            EditorTextView(
                text: $document.text,
                cursorPosition: $cursorPosition,
                fontSize: CGFloat(editorFontSize),
                palette: theme.palette
            )
            .padding(.horizontal, compactEditorSpacing ? 0 : 12)
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            if !hideStatusBar {
                StatusBarView(
                    text: document.text,
                    cursorPosition: cursorPosition,
                    encoding: $document.encoding,
                    lineEnding: $document.lineEnding,
                    palette: theme.palette
                )
            }
        }
        .background(theme.palette.base)
        .overlay(alignment: .topLeading) {
            WindowTitlebarConfigurator()
                .frame(width: 0, height: 0)
                .allowsHitTesting(false)
        }
        .preferredColorScheme(theme.colorScheme)
    }
}
