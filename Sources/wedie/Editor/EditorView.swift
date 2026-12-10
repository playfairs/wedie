import SwiftUI

struct EditorView: View {
    @Binding var document: WedieDocument
    @AppStorage("editorTheme") private var themeName = EditorTheme.rosePine.rawValue
    @AppStorage("editorFontSize") private var editorFontSize = 14.0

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
                .padding(.horizontal, 12)
                .padding(.top, 10)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            StatusBarView(
                text: document.text,
                encoding: $document.encoding,
                lineEnding: $document.lineEnding,
                palette: theme.palette
            )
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
