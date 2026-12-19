import AppKit
import SwiftUI
import wedieModeUI

struct CodeEditorPalette {
    let background: NSColor
    let sidebar: NSColor
    let foreground: NSColor
    let muted: NSColor
    let separator: NSColor
    let accent: NSColor
    let keyword: NSColor
    let typeName: NSColor
    let string: NSColor
    let comment: NSColor
    let number: NSColor
}

typealias CodeEditorTheme = SharedEditorTheme

extension SharedEditorTheme {
    var palette: CodeEditorPalette {
        switch self {
        case .rosePine:
            CodeEditorPalette(
                background: color(0x191724),
                sidebar: color(0x1F1D2E),
                foreground: color(0xE0DEF4),
                muted: color(0x6E6A86),
                separator: color(0x21202E),
                accent: color(0xEBBCBA),
                keyword: color(0xC4A7E7),
                typeName: color(0x9CCFD8),
                string: color(0xF6C177),
                comment: color(0x9893A5),
                number: color(0xEBBCBA)
            )
        case .rosePineDawn:
            CodeEditorPalette(
                background: color(0xFAF4ED),
                sidebar: color(0xFFF9F2),
                foreground: color(0x575279),
                muted: color(0x9893A5),
                separator: color(0xF2E9E1),
                accent: color(0xD7827E),
                keyword: color(0x7B4F9E),
                typeName: color(0x286F78),
                string: color(0x995000),
                comment: color(0x68647A),
                number: color(0xA34D49)
            )
        case .nord:
            CodeEditorPalette(
                background: color(0x2E3440),
                sidebar: color(0x3B4252),
                foreground: color(0xECEFF4),
                muted: color(0x7B88A1),
                separator: color(0x434C5E),
                accent: color(0x88C0D0),
                keyword: color(0x98B4D2),
                typeName: color(0x8FBCBB),
                string: color(0xA3BE8C),
                comment: color(0xA1AEC2),
                number: color(0xC29ABB)
            )
        case .gruvboxDark:
            CodeEditorPalette(
                background: color(0x282828),
                sidebar: color(0x32302F),
                foreground: color(0xEBDBB2),
                muted: color(0x928374),
                separator: color(0x3C3836),
                accent: color(0xFE8019),
                keyword: color(0xFF6655),
                typeName: color(0x83A598),
                string: color(0xB8BB26),
                comment: color(0xBDAE93),
                number: color(0xD3869B)
            )
        case .catppuccinMocha:
            CodeEditorPalette(
                background: color(0x1E1E2E),
                sidebar: color(0x181825),
                foreground: color(0xCDD6F4),
                muted: color(0x6C7086),
                separator: color(0x313244),
                accent: color(0xCBA6F7),
                keyword: color(0xCBA6F7),
                typeName: color(0x89DCEB),
                string: color(0xA6E3A1),
                comment: color(0x9399B2),
                number: color(0xFAB387)
            )
        case .midnight:
            CodeEditorPalette(
                background: color(0x191B24),
                sidebar: color(0x151720),
                foreground: color(0xDCE0EA),
                muted: color(0x7E8494),
                separator: color(0x292C38),
                accent: color(0xAFA0F5),
                keyword: color(0xC4A7E7),
                typeName: color(0x8BD5CA),
                string: color(0xA6DA95),
                comment: color(0x989EAE),
                number: color(0xF5A97F)
            )
        case .graphite:
            CodeEditorPalette(
                background: color(0x202020),
                sidebar: color(0x191919),
                foreground: color(0xE2E2E2),
                muted: color(0x858585),
                separator: color(0x353535),
                accent: color(0x75BFFF),
                keyword: color(0xC586C0),
                typeName: color(0x4EC9B0),
                string: color(0xCE9178),
                comment: color(0x9B9B9B),
                number: color(0xB5CEA8)
            )
        case .paper:
            CodeEditorPalette(
                background: color(0xF5F3EE),
                sidebar: color(0xECEAE4),
                foreground: color(0x353535),
                muted: color(0x88847D),
                separator: color(0xD9D5CC),
                accent: color(0x526FB0),
                keyword: color(0x8B4BA8),
                typeName: color(0x1F6D8A),
                string: color(0x496E2C),
                comment: color(0x6F6B63),
                number: color(0x9A4A1A)
            )
        }
    }

    private func color(_ hex: UInt32) -> NSColor {
        NSColor(
            srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}
