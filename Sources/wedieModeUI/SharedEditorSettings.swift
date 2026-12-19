import Foundation
import SwiftUI

public enum SharedEditorSettings {
    public static let themeKey = "editorTheme"
    public static let hideStatusBarKey = "hideStatusBar"
    public static let hideTitlebarKey = "hideTitlebarAndTrafficLights"
    public static let defaultTheme = SharedEditorTheme.rosePine.rawValue

    public static func migrateLegacyPreferences(in defaults: UserDefaults = .standard) {
        if defaults.object(forKey: themeKey) == nil,
           let legacyTheme = defaults.string(forKey: "wedieagain.theme"),
           SharedEditorTheme(rawValue: legacyTheme) != nil {
            defaults.set(legacyTheme, forKey: themeKey)
        }

        if defaults.object(forKey: hideStatusBarKey) == nil,
           let legacyHideStatusBar = defaults.object(forKey: "wedieagain.hideStatusBar") as? Bool {
            defaults.set(legacyHideStatusBar, forKey: hideStatusBarKey)
        }
    }
}

public enum SharedEditorTheme: String, CaseIterable, Identifiable {
    case rosePine
    case rosePineDawn
    case nord
    case gruvboxDark
    case catppuccinMocha
    case midnight
    case graphite
    case paper

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .rosePine:
            "Rosé Pine"
        case .rosePineDawn:
            "Rosé Pine Dawn"
        case .nord:
            "Nord"
        case .gruvboxDark:
            "Gruvbox Dark"
        case .catppuccinMocha:
            "Catppuccin Mocha"
        case .midnight:
            "Midnight"
        case .graphite:
            "Graphite"
        case .paper:
            "Paper"
        }
    }

    public var colorScheme: ColorScheme {
        switch self {
        case .rosePineDawn, .paper:
            .light
        default:
            .dark
        }
    }
}
