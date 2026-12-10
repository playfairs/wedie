import Foundation
import XCTest
@testable import wedie

final class DocumentEncodingTests: XCTestCase {
    func testDetectsAndPreservesUTF8AndLineEndings() throws {
        let source = Data([0xEF, 0xBB, 0xBF]) + Data("first\r\nsecond\r\n".utf8)

        let document = try DocumentStorage.decode(source)
        let saved = try DocumentStorage.encode(
            document.text,
            encoding: document.encoding,
            lineEnding: document.lineEnding,
            byteOrderMarkEncoding: document.byteOrderMarkEncoding
        )

        XCTAssertEqual(document.text, "first\nsecond\n")
        XCTAssertEqual(document.encoding, .utf8)
        XCTAssertEqual(document.lineEnding, .crlf)
        XCTAssertEqual(saved, source)
    }

    func testDecodesLatin1AndRejectsUnrepresentableText() throws {
        let document = try DocumentStorage.decode(Data([0x63, 0x61, 0x66, 0xE9]))

        XCTAssertEqual(document.text, "café")
        XCTAssertEqual(document.encoding, .isoLatin1)
        XCTAssertThrowsError(
            try DocumentStorage.encode(
                "こんにちは",
                encoding: .isoLatin1,
                lineEnding: .lf,
                byteOrderMarkEncoding: nil
            )
        )
    }

    func testEncodesSelectedLineEnding() throws {
        let encoded = try DocumentStorage.encode(
            "first\nsecond\n",
            encoding: .utf8,
            lineEnding: .crlf,
            byteOrderMarkEncoding: nil
        )

        XCTAssertEqual(String(data: encoded, encoding: .utf8), "first\r\nsecond\r\n")
    }

    func testDetectsBOMlessUTF16AndRejectsBinaryData() throws {
        let source = Data([0x68, 0x00, 0x69, 0x00])
        let document = try DocumentStorage.decode(source)

        XCTAssertEqual(document.text, "hi")
        XCTAssertEqual(document.encoding, .utf16LittleEndian)
        XCTAssertThrowsError(
            try DocumentStorage.decode(Data([0x89, 0x50, 0x4E, 0x47, 0x00, 0x01]))
        )
    }
}
