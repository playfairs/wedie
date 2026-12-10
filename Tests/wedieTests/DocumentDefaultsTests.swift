import Foundation
import XCTest
@testable import wedie

final class DocumentDefaultsTests: XCTestCase {
    func testDocumentAutosavesInPlace() {
        XCTAssertTrue(WedieDocument.autosavesInPlace)
    }

    func testNewDocumentUsesSavedDefaults() throws {
        let suiteName = "wedie.tests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        defaults.set(DocumentEncoding.isoLatin1.rawValue, forKey: DocumentDefaults.encodingKey)
        defaults.set(LineEnding.crlf.rawValue, forKey: DocumentDefaults.lineEndingKey)

        let document = DocumentDefaults.makeDocument(from: defaults)

        XCTAssertEqual(document.encoding, .isoLatin1)
        XCTAssertEqual(document.lineEnding, .crlf)
    }

    func testInvalidSavedDefaultsUseUTF8AndLF() throws {
        let suiteName = "wedie.tests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        defaults.set("invalid-encoding", forKey: DocumentDefaults.encodingKey)
        defaults.set("invalid-line-ending", forKey: DocumentDefaults.lineEndingKey)

        let document = DocumentDefaults.makeDocument(from: defaults)

        XCTAssertEqual(document.encoding, .utf8)
        XCTAssertEqual(document.lineEnding, .lf)
    }
}
