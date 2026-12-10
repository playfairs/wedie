import SwiftUI

struct StatusBarView: View {
    let text: String
    let cursorPosition: EditorCursorPosition
    @Binding var encoding: DocumentEncoding
    @Binding var lineEnding: LineEnding
    let palette: EditorPalette

    var body: some View {
        HStack(spacing: 12) {
            HStack(spacing: 12) {
                Text("\(CharacterCounter.count(in: text)) characters")
                Text("\(LineCounter.count(in: text)) lines")
            }
            .foregroundStyle(palette.muted)
            .frame(maxWidth: .infinity, alignment: .leading)

            Text("Ln \(cursorPosition.line), Col \(cursorPosition.column)")
                .foregroundStyle(palette.muted)
                .fixedSize()

            Menu {
                ForEach(DocumentEncoding.allCases) { option in
                    Button(option.name) {
                        encoding = option
                    }
                }
            } label: {
                Text(encoding.name)
            }
            .menuStyle(.borderlessButton)
            .fixedSize()
            .foregroundStyle(palette.subtle)

            Menu {
                ForEach(LineEnding.allCases) { option in
                    Button(option.name) {
                        lineEnding = option
                    }
                }
            } label: {
                Text(lineEnding.name)
            }
            .menuStyle(.borderlessButton)
            .fixedSize()
            .foregroundStyle(palette.subtle)
        }
        .font(.system(size: 11))
        .tint(palette.accent)
        .padding(.horizontal, 12)
        .padding(.vertical, 5)
        .background(palette.surface)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(palette.separator)
                .frame(height: 1)
        }
    }
}
