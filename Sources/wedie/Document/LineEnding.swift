enum LineEnding: String, CaseIterable, Identifiable {
    case lf
    case crlf

    var id: String { rawValue }

    var name: String {
        switch self {
        case .lf:
            "LF"
        case .crlf:
            "CRLF"
        }
    }
}
