import XCTest
@testable import wedie

final class CharacterCounterTests: XCTestCase {
    func testCountsUnicodeCharacters() {
        XCTAssertEqual(CharacterCounter.count(in: "café"), 4)
        XCTAssertEqual(CharacterCounter.count(in: "👩‍💻"), 1)
        XCTAssertEqual(CharacterCounter.count(in: "one\ntwo"), 7)
    }
}
