import Foundation

enum DocumentEncoding: String, CaseIterable, Identifiable {
    case ascii
    case isoLatin1
    case utf8
    case utf16BigEndian
    case utf16LittleEndian
    case utf32BigEndian
    case utf32LittleEndian

    var id: String { rawValue }

    var name: String {
        switch self {
        case .ascii:
            "ASCII"
        case .isoLatin1:
            "ISO-8859-1"
        case .utf8:
            "UTF-8"
        case .utf16BigEndian:
            "UTF-16 BE"
        case .utf16LittleEndian:
            "UTF-16 LE"
        case .utf32BigEndian:
            "UTF-32 BE"
        case .utf32LittleEndian:
            "UTF-32 LE"
        }
    }

    var stringEncoding: String.Encoding {
        switch self {
        case .ascii:
            .ascii
        case .isoLatin1:
            .isoLatin1
        case .utf8:
            .utf8
        case .utf16BigEndian:
            .utf16BigEndian
        case .utf16LittleEndian:
            .utf16LittleEndian
        case .utf32BigEndian:
            .utf32BigEndian
        case .utf32LittleEndian:
            .utf32LittleEndian
        }
    }
}
