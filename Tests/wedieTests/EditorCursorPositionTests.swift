import XCTest
@testable import wedie

final class EditorCursorPositionTests: XCTestCase {
    func testPositionUsesOneBasedLineAndColumnWithUnicode() {
        let text = "café\n👩‍💻x"
        let secondLineLocation = ("café\n👩‍💻" as NSString).length

        XCTAssertEqual(
            EditorCursorPosition(utf16Location: secondLineLocation, in: text),
            EditorCursorPosition(line: 2, column: 2)
        )
    }

    func testPositionClampsOutOfRangeLocations() {
        XCTAssertEqual(
            EditorCursorPosition(utf16Location: 100, in: "one"),
            EditorCursorPosition(line: 1, column: 4)
        )
    }
}
