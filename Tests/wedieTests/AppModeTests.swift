import XCTest
@testable import wedieMode

final class AppModeTests: XCTestCase {
    func testReadsModeFromRelaunchArguments() {
        XCTAssertEqual(
            AppMode.from(arguments: ["wedie-launcher", "--wedie-mode=wedieagain"]),
            .wedieagain
        )
        XCTAssertNil(AppMode.from(arguments: ["wedie-launcher"]))
    }

    func testForwardsDocumentArgumentsWithoutModeSelector() {
        XCTAssertEqual(
            AppMode.forwardedArguments(
                from: ["wedie-launcher", "--wedie-mode=wedieagain", "/tmp/example.swift"]
            ),
            ["/tmp/example.swift"]
        )
    }

    func testModeHasMatchingExecutableAndDisplayName() {
        XCTAssertEqual(AppMode.wedie.executableName, "wedie")
        XCTAssertEqual(AppMode.wedieagain.executableName, "wedieagain")
        XCTAssertEqual(AppMode.wedieagain.title, "WeDie (Again)")
    }
}
