import XCTest
@testable import wedie

final class LineCounterTests: XCTestCase {
    func testCountsEmptyAndTrailingLines() {
        XCTAssertEqual(LineCounter.count(in: ""), 1)
        XCTAssertEqual(LineCounter.count(in: "one\ntwo"), 2)
        XCTAssertEqual(LineCounter.count(in: "one\n"), 2)
    }
}
