import Foundation
import XCTest
@testable import wedieagain

@MainActor
final class CodeWorkspaceModelTests: XCTestCase {
    func testOpeningFilesUsesTabsInTheCurrentWorkspace() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("wedie-workspace-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer {
            try? FileManager.default.removeItem(at: directory)
        }

        let firstURL = directory.appendingPathComponent("first.swift")
        let secondURL = directory.appendingPathComponent("second.swift")
        try "let first = 1".write(to: firstURL, atomically: true, encoding: .utf8)
        try "let second = 2".write(to: secondURL, atomically: true, encoding: .utf8)

        let workspace = CodeWorkspaceModel()
        workspace.openFiles(at: [firstURL, secondURL])

        XCTAssertEqual(workspace.tabs.count, 2)
        XCTAssertEqual(workspace.selectedTab?.url, secondURL)
        XCTAssertEqual(workspace.selectedTab?.source, "let second = 2")
        XCTAssertEqual(workspace.selectedTab?.scrollFraction, 0)

        workspace.openFile(firstURL)

        XCTAssertEqual(workspace.tabs.count, 2)
        XCTAssertEqual(workspace.selectedTab?.url, firstURL)
    }

    func testNewTabAndTabNavigation() {
        let workspace = CodeWorkspaceModel()
        let initialTabID = workspace.selectedTabID

        workspace.newTab()
        let secondTabID = workspace.selectedTabID

        XCTAssertNotEqual(initialTabID, secondTabID)
        XCTAssertEqual(workspace.tabs.count, 2)

        workspace.selectPreviousTab()

        XCTAssertEqual(workspace.selectedTabID, initialTabID)
    }

    func testEachTabRestoresItsOwnCursorLine() {
        let workspace = CodeWorkspaceModel()
        let firstSource = (1...100).map { "line \($0)" }.joined(separator: "\n")
        let secondSource = (1...345).map { "line \($0)" }.joined(separator: "\n")
        workspace.updateSource(firstSource)

        let firstLineLocation = (firstSource as NSString).range(of: "line 40").location
        workspace.updateSelection(NSRange(location: firstLineLocation, length: 0))
        workspace.newTab()
        workspace.updateSource(secondSource)

        let secondLineLocation = (secondSource as NSString).range(of: "line 32").location
        workspace.updateSelection(NSRange(location: secondLineLocation, length: 0))

        workspace.selectPreviousTab()
        guard let firstTab = workspace.selectedTab else {
            XCTFail("Expected the first tab to remain selected")
            return
        }
        XCTAssertEqual(
            CodeCursorPosition(utf16Location: firstTab.selectedRange.location, in: firstTab.source).line,
            40
        )

        workspace.selectNextTab()
        guard let secondTab = workspace.selectedTab else {
            XCTFail("Expected the second tab to remain selected")
            return
        }
        XCTAssertEqual(
            CodeCursorPosition(utf16Location: secondTab.selectedRange.location, in: secondTab.source).line,
            32
        )
    }

    func testEachTabRestoresItsOwnScrollPosition() {
        let workspace = CodeWorkspaceModel()
        let firstTabID = workspace.selectedTabID
        workspace.updateScrollFraction(0.4, for: firstTabID)

        workspace.newTab()
        let secondTabID = workspace.selectedTabID
        XCTAssertEqual(workspace.selectedTab?.scrollFraction, 0)
        workspace.updateScrollFraction(0.8, for: secondTabID)

        workspace.selectPreviousTab()
        XCTAssertEqual(workspace.selectedTab?.scrollFraction, 0.4)

        workspace.selectNextTab()
        XCTAssertEqual(workspace.selectedTab?.scrollFraction, 0.8)
    }

    func testAutosaveWritesModifiedFilesOnlyWhenEnabled() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("wedie-autosave-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer {
            try? FileManager.default.removeItem(at: directory)
        }

        let url = directory.appendingPathComponent("autosave.swift")
        try "before".write(to: url, atomically: true, encoding: .utf8)

        let defaults = UserDefaults.standard
        let previousSetting = defaults.object(forKey: CodeEditorConfiguration.autoSaveKey)
        defer {
            if let previousSetting {
                defaults.set(previousSetting, forKey: CodeEditorConfiguration.autoSaveKey)
            } else {
                defaults.removeObject(forKey: CodeEditorConfiguration.autoSaveKey)
            }
        }

        let workspace = CodeWorkspaceModel()
        workspace.openFile(url)
        workspace.updateSource("after")

        defaults.set(false, forKey: CodeEditorConfiguration.autoSaveKey)
        workspace.autosaveModifiedFiles()
        XCTAssertEqual(try String(contentsOf: url, encoding: .utf8), "before")

        defaults.set(true, forKey: CodeEditorConfiguration.autoSaveKey)
        workspace.autosaveModifiedFiles()
        XCTAssertEqual(try String(contentsOf: url, encoding: .utf8), "after")
        XCTAssertFalse(workspace.selectedTab?.isModified ?? true)
    }
}
