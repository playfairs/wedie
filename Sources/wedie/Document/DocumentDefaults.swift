import Foundation

enum DocumentDefaults {
    static let encodingKey = "defaultDocumentEncoding"
    static let lineEndingKey = "defaultLineEnding"

    static func makeDocument(from defaults: UserDefaults = .standard) -> WedieDocument {
        makeDocument(
            encoding: defaults.string(forKey: encodingKey) ?? "",
            lineEnding: defaults.string(forKey: lineEndingKey) ?? ""
        )
    }

    static func makeDocument(encoding: String, lineEnding: String) -> WedieDocument {
        let encoding = DocumentEncoding(rawValue: encoding) ?? .utf8
        let lineEnding = LineEnding(rawValue: lineEnding) ?? .lf

        return WedieDocument(encoding: encoding, lineEnding: lineEnding)
    }
}
