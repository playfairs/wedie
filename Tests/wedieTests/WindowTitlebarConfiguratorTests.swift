import AppKit
import XCTest
@testable import wedie

final class WindowTitlebarConfiguratorTests: XCTestCase {
    func testHiddenTitlebarUsesKeyCapableBorderlessWindow() {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 400, height: 300),
            styleMask: [.titled, .closable, .resizable],
            backing: .buffered,
            defer: false
        )
        let configurator = TitlebarConfigurationView(frame: .zero)
        window.contentView?.addSubview(configurator)

        configurator.hideTitlebarAndTrafficLights = true

        XCTAssertFalse(window.styleMask.contains(.titled))
        XCTAssertTrue(window.styleMask.contains(.closable))
        XCTAssertTrue(window.canBecomeKey)

        configurator.hideTitlebarAndTrafficLights = false

        XCTAssertTrue(window.styleMask.contains(.titled))
    }
}
