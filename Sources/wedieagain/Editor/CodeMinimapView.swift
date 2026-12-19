import AppKit
import SwiftUI

struct CodeMinimapView: View {
    let source: String
    let language: CodeLanguage
    let palette: CodeEditorPalette
    @Binding var scrollFraction: CGFloat
    @Binding var viewportFraction: CGFloat
    @Binding var requestedScrollFraction: CGFloat?
    @State private var lines = [MinimapLine]()

    var body: some View {
        GeometryReader { geometry in
            let indicatorHeight = min(
                geometry.size.height,
                max(24, geometry.size.height * viewportFraction)
            )
            let scrollRange = max(0, geometry.size.height - indicatorHeight)

            ZStack(alignment: .topLeading) {
                Canvas { context, size in
                    drawLines(in: &context, size: size)
                }

                Rectangle()
                    .fill(Color(nsColor: palette.accent).opacity(0.1))
                    .overlay {
                        Rectangle()
                            .stroke(Color(nsColor: palette.accent).opacity(0.55), lineWidth: 1)
                    }
                    .frame(height: indicatorHeight)
                    .offset(y: scrollRange * scrollFraction)
            }
            .padding(.horizontal, 8)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        let fraction = scrollRange == 0
                            ? 0
                            : (gesture.location.y - indicatorHeight / 2) / scrollRange
                        requestedScrollFraction = min(max(fraction, 0), 1)
                    }
            )
        }
        .background(Color(nsColor: palette.sidebar))
        .onAppear(perform: updateLines)
        .onChange(of: source) { _, _ in
            updateLines()
        }
        .onChange(of: language) { _, _ in
            updateLines()
        }
    }

    private func drawLines(in context: inout GraphicsContext, size: CGSize) {
        guard !lines.isEmpty else {
            return
        }

        let rowHeight = size.height / CGFloat(lines.count)
        let maxLength = max(lines.map(\.length).max() ?? 1, 1)
        let height = max(0.7, min(2, rowHeight * 0.62))

        for (index, line) in lines.enumerated() where line.length > line.indentation {
            let indentation = CGFloat(line.indentation) / CGFloat(maxLength) * size.width * 0.6
            let lineWidth = CGFloat(line.length - line.indentation) / CGFloat(maxLength) * size.width
            let x = min(indentation, max(0, size.width - 1))
            let width = min(max(1, lineWidth), size.width - x)
            let y = CGFloat(index) * rowHeight + max(0, (rowHeight - height) / 2)
            let rect = CGRect(x: x, y: y, width: width, height: height)
            context.fill(
                Path(roundedRect: rect, cornerRadius: height / 2),
                with: .color(Color(nsColor: color(for: line.kind).withAlphaComponent(0.8)))
            )
        }
    }

    private func color(for kind: CodeSyntaxToken.Kind?) -> NSColor {
        switch kind {
        case .keyword, .function:
            palette.keyword
        case .declaration, .property, .typeName:
            palette.typeName
        case .string:
            palette.string
        case .comment:
            palette.comment
        case .number:
            palette.number
        case nil:
            palette.foreground
        }
    }

    private func updateLines() {
        let text = source as NSString
        guard text.length > 0 else {
            lines = [MinimapLine(length: 0, indentation: 0, kind: nil)]
            return
        }

        var lineRanges = [NSRange]()
        var lineContents = [String]()
        var location = 0

        while location < text.length {
            var start = 0
            var end = 0
            var contentsEnd = 0
            text.getLineStart(
                &start,
                end: &end,
                contentsEnd: &contentsEnd,
                for: NSRange(location: location, length: 0)
            )
            lineRanges.append(NSRange(location: start, length: end - start))
            lineContents.append(
                text.substring(with: NSRange(location: start, length: contentsEnd - start))
            )
            location = end
        }

        if source.hasSuffix("\n") || source.hasSuffix("\r") {
            lineRanges.append(NSRange(location: text.length, length: 0))
            lineContents.append("")
        }

        var kinds = [CodeSyntaxToken.Kind?](repeating: nil, count: lineRanges.count)
        var lineIndex = 0
        for token in CodeSyntaxHighlighter.tokens(in: source, language: language) {
            while lineIndex < lineRanges.count - 1,
                  token.range.location >= NSMaxRange(lineRanges[lineIndex]) {
                lineIndex += 1
            }
            if kinds[lineIndex] == nil {
                kinds[lineIndex] = token.kind
            }
        }

        lines = lineContents.enumerated().map { index, content in
            let indentation = content.prefix { $0 == " " || $0 == "\t" }.count
            return MinimapLine(
                length: content.count,
                indentation: indentation,
                kind: kinds[index]
            )
        }
    }
}

private struct MinimapLine {
    let length: Int
    let indentation: Int
    let kind: CodeSyntaxToken.Kind?
}
