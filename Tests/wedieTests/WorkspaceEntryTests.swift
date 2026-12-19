import Foundation
import XCTest
@testable import wedieagain

final class WorkspaceEntryTests: XCTestCase {
    func testReadsVisibleFilesAndSortsDirectoriesFirst() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("wedie-explorer-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer {
            try? FileManager.default.removeItem(at: root)
        }

        try FileManager.default.createDirectory(
            at: root.appendingPathComponent("folder", isDirectory: true),
            withIntermediateDirectories: false
        )
        try Data().write(to: root.appendingPathComponent("zeta.swift"))
        try Data().write(to: root.appendingPathComponent(".hidden"))
        try Data().write(to: root.appendingPathComponent("alpha.swift"))

        let entries = try WorkspaceEntry.read(contentsOf: root, showHiddenFiles: false)
        XCTAssertEqual(entries.map(\.name), ["folder", "alpha.swift", "zeta.swift"])

        let entriesIncludingHidden = try WorkspaceEntry.read(contentsOf: root, showHiddenFiles: true)
        XCTAssertTrue(entriesIncludingHidden.contains(where: { $0.name == ".hidden" }))
    }
}
