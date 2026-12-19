import SwiftUI
import wedieModeUI

struct EditorPalette {
    let base: Color
    let surface: Color
    let muted: Color
    let subtle: Color
    let text: Color
    let accent: Color
    let separator: Color
}

typealias EditorTheme = SharedEditorTheme

extension SharedEditorTheme {
    var palette: EditorPalette {
        switch self {
        case .rosePine:
            EditorPalette(
                base: Color(hex: 0x191724),
                surface: Color(hex: 0x1F1D2E),
                muted: Color(hex: 0x6E6A86),
                subtle: Color(hex: 0x908CAA),
                text: Color(hex: 0xE0DEF4),
                accent: Color(hex: 0xEBBCBA),
                separator: Color(hex: 0x21202E)
            )
        case .rosePineDawn:
            EditorPalette(
                base: Color(hex: 0xFAF4ED),
                surface: Color(hex: 0xFFF9F2),
                muted: Color(hex: 0x9893A5),
                subtle: Color(hex: 0x797593),
                text: Color(hex: 0x575279),
                accent: Color(hex: 0xD7827E),
                separator: Color(hex: 0xF2E9E1)
            )
        case .nord:
            EditorPalette(
                base: Color(hex: 0x2E3440),
                surface: Color(hex: 0x3B4252),
                muted: Color(hex: 0x7B88A1),
                subtle: Color(hex: 0xD8DEE9),
                text: Color(hex: 0xECEFF4),
                accent: Color(hex: 0x88C0D0),
                separator: Color(hex: 0x434C5E)
            )
        case .gruvboxDark:
            EditorPalette(
                base: Color(hex: 0x282828),
                surface: Color(hex: 0x32302F),
                muted: Color(hex: 0x928374),
                subtle: Color(hex: 0xBDAE93),
                text: Color(hex: 0xEBDBB2),
                accent: Color(hex: 0xFE8019),
                separator: Color(hex: 0x3C3836)
            )
        case .catppuccinMocha:
            EditorPalette(
                base: Color(hex: 0x1E1E2E),
                surface: Color(hex: 0x181825),
                muted: Color(hex: 0x6C7086),
                subtle: Color(hex: 0xA6ADC8),
                text: Color(hex: 0xCDD6F4),
                accent: Color(hex: 0xCBA6F7),
                separator: Color(hex: 0x313244)
            )
        case .midnight:
            EditorPalette(
                base: Color(hex: 0x191B24),
                surface: Color(hex: 0x151720),
                muted: Color(hex: 0x7E8494),
                subtle: Color(hex: 0xA7ADBC),
                text: Color(hex: 0xDCE0EA),
                accent: Color(hex: 0xAFA0F5),
                separator: Color(hex: 0x292C38)
            )
        case .graphite:
            EditorPalette(
                base: Color(hex: 0x202020),
                surface: Color(hex: 0x191919),
                muted: Color(hex: 0x858585),
                subtle: Color(hex: 0xB0B0B0),
                text: Color(hex: 0xE2E2E2),
                accent: Color(hex: 0x75BFFF),
                separator: Color(hex: 0x353535)
            )
        case .paper:
            EditorPalette(
                base: Color(hex: 0xF5F3EE),
                surface: Color(hex: 0xECEAE4),
                muted: Color(hex: 0x88847D),
                subtle: Color(hex: 0x6B675F),
                text: Color(hex: 0x353535),
                accent: Color(hex: 0x526FB0),
                separator: Color(hex: 0xD9D5CC)
            )
        }
    }
}

private extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}
