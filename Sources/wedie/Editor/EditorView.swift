import SwiftUI

struct EditorView: View {
    @Binding var document: WedieDocument
    @AppStorage("editorTheme") private var themeName = EditorTheme.rosePine.rawValue
    @AppStorage("editorFontSize") private var editorFontSize = 14.0
    @AppStorage("hideStatusBar") private var hideStatusBar = false
    @AppStorage("compactEditorSpacing") private var compactEditorSpacing = false

    private var theme: EditorTheme {
        EditorTheme(rawValue: themeName) ?? .rosePine
    }

    var body: some View {
        VStack(spacing: 0) {
            TextEditor(text: $document.text)
                .font(.system(size: CGFloat(editorFontSize), design: .monospaced))
                .foregroundColor(theme.palette.text)
                .tint(theme.palette.accent)
                .scrollContentBackground(.hidden)
                .padding(.horizontal, compactEditorSpacing ? 0 : 12)
                .padding(.top, compactEditorSpacing ? 0 : 10)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            if !hideStatusBar {
                StatusBarView(
                    text: document.text,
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
