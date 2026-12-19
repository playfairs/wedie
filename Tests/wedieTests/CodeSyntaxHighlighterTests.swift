import AppKit
import XCTest
@testable import wedieagain

final class CodeSyntaxHighlighterTests: XCTestCase {
    func testDetectsLanguageFromFileExtension() {
        XCTAssertEqual(CodeLanguage(fileExtension: "swift"), .swift)
        XCTAssertEqual(CodeLanguage(fileExtension: "PY"), .python)
        XCTAssertEqual(CodeLanguage(fileExtension: "unknown"), .plainText)
    }

    func testIgnoresKeywordTextInsideStringsAndComments() {
        let source = #"func greet() { let message = "if return" // return"# + "\n}"
        let tokens = CodeSyntaxHighlighter.tokens(in: source, language: .swift)
        let text = source as NSString
        let keywordTokens = tokens
            .filter { $0.kind == .keyword }
            .map { text.substring(with: $0.range) }
        let stringTokens = tokens
            .filter { $0.kind == .string }
            .map { text.substring(with: $0.range) }
        let commentTokens = tokens
            .filter { $0.kind == .comment }
            .map { text.substring(with: $0.range) }

        XCTAssertEqual(keywordTokens, ["func", "let"])
        XCTAssertEqual(stringTokens, [#""if return""#])
        XCTAssertEqual(commentTokens, ["// return"])
        XCTAssertTrue(tokens.contains(where: {
            $0.kind == .function && text.substring(with: $0.range) == "greet"
        }))
    }

    func testHighlightsJSONLiteralsAndPreservesRustLifetimes() {
        let json = #"{"ready": true, "value": null}"#
        let jsonTokens = CodeSyntaxHighlighter.tokens(in: json, language: .json)
        let jsonText = json as NSString
        XCTAssertEqual(
            jsonTokens.filter { $0.kind == .keyword }.map { jsonText.substring(with: $0.range) },
            ["true", "null"]
        )

        let rust = "fn borrow<'a>(value: &'a str) -> &'static str { 'x' }"
        let rustTokens = CodeSyntaxHighlighter.tokens(in: rust, language: .rust)
        let rustText = rust as NSString
        XCTAssertEqual(
            rustTokens.filter { $0.kind == .string }.map { rustText.substring(with: $0.range) },
            ["'x'"]
        )
        XCTAssertFalse(
            rustTokens.contains(where: {
                rustText.substring(with: $0.range) == "static"
            })
        )
    }

    func testHandlesSwiftRawStringsAndUnhighlightedMemberNames() {
        let swift = "let raw = #\"if return\"#\nlet result = true"
        let swiftTokens = CodeSyntaxHighlighter.tokens(in: swift, language: .swift)
        let swiftText = swift as NSString
        XCTAssertEqual(
            swiftTokens.filter { $0.kind == .string }.map { swiftText.substring(with: $0.range) },
            ["#" + "\"if return\"" + "#"]
        )

        let javascript = "object.if()"
        let javascriptTokens = CodeSyntaxHighlighter.tokens(in: javascript, language: .javascript)
        let javascriptText = javascript as NSString
        XCTAssertFalse(
            javascriptTokens.contains(where: {
                javascriptText.substring(with: $0.range) == "if"
            })
        )
    }

    func testHighlightsFunctionsAndMemberProperties() {
        let source = "func greet() { print(user.name) }"
        let tokens = CodeSyntaxHighlighter.tokens(in: source, language: .swift)
        let text = source as NSString
        let highlights = Dictionary(
            uniqueKeysWithValues: tokens.map {
                (text.substring(with: $0.range), $0.kind)
            }
        )

        XCTAssertEqual(highlights["greet"], .function)
        XCTAssertEqual(highlights["print"], .function)
        XCTAssertEqual(highlights["name"], .property)
    }

    func testSyntaxColorsMeetReadableContrastAcrossThemes() {
        for theme in CodeEditorTheme.allCases {
            let palette = theme.palette
            let colors = [
                ("keyword", palette.keyword),
                ("type", palette.typeName),
                ("string", palette.string),
                ("comment", palette.comment),
                ("number", palette.number)
            ]
            for (name, color) in colors {
                XCTAssertGreaterThanOrEqual(
                    contrastRatio(color, palette.background),
                    4.5,
                    "\(theme.rawValue) \(name) color has low contrast"
                )
            }
        }
    }

    private func contrastRatio(_ first: NSColor, _ second: NSColor) -> CGFloat {
        let firstLuminance = relativeLuminance(first)
        let secondLuminance = relativeLuminance(second)
        let lighter = max(firstLuminance, secondLuminance)
        let darker = min(firstLuminance, secondLuminance)
        return (lighter + 0.05) / (darker + 0.05)
    }

    private func relativeLuminance(_ color: NSColor) -> CGFloat {
        let color = color.usingColorSpace(.deviceRGB)!
        let channels = [color.redComponent, color.greenComponent, color.blueComponent]
            .map { channel in
                channel <= 0.04045
                    ? channel / 12.92
                    : pow((channel + 0.055) / 1.055, 2.4)
            }
        return 0.2126 * channels[0] + 0.7152 * channels[1] + 0.0722 * channels[2]
    }
}
