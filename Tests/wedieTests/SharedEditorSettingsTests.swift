import XCTest
import wedieModeUI
@testable import wedieagain

final class SharedEditorSettingsTests: XCTestCase {
    func testThemeAndVisibilitySettingsUseSharedKeys() {
        XCTAssertEqual(CodeEditorConfiguration.themeKey, SharedEditorSettings.themeKey)
        XCTAssertEqual(CodeEditorConfiguration.hideStatusBarKey, SharedEditorSettings.hideStatusBarKey)
        XCTAssertEqual(CodeEditorConfiguration.hideTitlebarKey, SharedEditorSettings.hideTitlebarKey)
        XCTAssertEqual(SharedEditorTheme.allCases.count, 8)
    }

    func testMigratesExistingWeDieAgainPreferences() {
        let suiteName = "wedie-shared-settings-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer {
            defaults.removePersistentDomain(forName: suiteName)
        }

        defaults.set(SharedEditorTheme.graphite.rawValue, forKey: "wedieagain.theme")
        defaults.set(true, forKey: "wedieagain.hideStatusBar")

        SharedEditorSettings.migrateLegacyPreferences(in: defaults)

        XCTAssertEqual(defaults.string(forKey: SharedEditorSettings.themeKey), "graphite")
        XCTAssertTrue(defaults.bool(forKey: SharedEditorSettings.hideStatusBarKey))
    }
}
