import Foundation

enum DocumentStorageError: LocalizedError {
    case unreadableFile
    case unsupportedEncoding
    case unrepresentableText(DocumentEncoding)

    var errorDescription: String? {
        switch self {
        case .unreadableFile:
            "The selected file does not contain readable text."
        case .unsupportedEncoding:
            "The selected file uses an unsupported or invalid text encoding."
        case let .unrepresentableText(encoding):
            "The document contains characters that cannot be saved as \(encoding.name)."
        }
    }
}

enum DocumentStorage {
    struct Contents {
        let text: String
        let encoding: DocumentEncoding
        let lineEnding: LineEnding
        let byteOrderMarkEncoding: DocumentEncoding?
    }

    static func decode(_ data: Data) throws -> Contents {
        let (encoding, byteOrderMarkEncoding, payload) = detectEncoding(in: data)
        guard let decoded = String(data: payload, encoding: encoding.stringEncoding) else {
            throw DocumentStorageError.unsupportedEncoding
        }
        guard isPlainText(decoded) else {
            throw DocumentStorageError.unsupportedEncoding
        }

        let lineEnding: LineEnding = decoded.contains("\r\n") ? .crlf : .lf
        let normalized = decoded
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")

        return Contents(
            text: normalized,
            encoding: encoding,
            lineEnding: lineEnding,
            byteOrderMarkEncoding: byteOrderMarkEncoding
        )
    }

    static func encode(
        _ text: String,
        encoding: DocumentEncoding,
        lineEnding: LineEnding,
        byteOrderMarkEncoding: DocumentEncoding?
    ) throws -> Data {
        let normalized = text
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
        let contents = lineEnding == .crlf
            ? normalized.replacingOccurrences(of: "\n", with: "\r\n")
            : normalized

        guard let encoded = contents.data(using: encoding.stringEncoding, allowLossyConversion: false) else {
            throw DocumentStorageError.unrepresentableText(encoding)
        }

        guard byteOrderMarkEncoding == encoding, let byteOrderMark = byteOrderMark(for: encoding) else {
            return encoded
        }

        return byteOrderMark + encoded
    }

    private static func detectEncoding(in data: Data) -> (DocumentEncoding, DocumentEncoding?, Data) {
        let signatures: [(DocumentEncoding, [UInt8])] = [
            (.utf32BigEndian, [0x00, 0x00, 0xFE, 0xFF]),
            (.utf32LittleEndian, [0xFF, 0xFE, 0x00, 0x00]),
            (.utf8, [0xEF, 0xBB, 0xBF]),
            (.utf16BigEndian, [0xFE, 0xFF]),
            (.utf16LittleEndian, [0xFF, 0xFE])
        ]

        for (encoding, signature) in signatures where data.starts(with: signature) {
            return (encoding, encoding, data.dropFirst(signature.count))
        }

        if let encoding = detectUTF16(in: data) {
            return (encoding, nil, data)
        }

        if let decoded = String(data: data, encoding: .utf8) {
            return (.utf8, nil, Data(decoded.utf8))
        }

        return (.isoLatin1, nil, data)
    }

    private static func detectUTF16(in data: Data) -> DocumentEncoding? {
        let bytes = Array(data.prefix(4096))
        guard bytes.count >= 4, data.count.isMultiple(of: 2) else {
            return nil
        }

        let evenNulls = stride(from: 0, to: bytes.count, by: 2).filter { bytes[$0] == 0 }.count
        let oddNulls = stride(from: 1, to: bytes.count, by: 2).filter { bytes[$0] == 0 }.count
        let requiredNulls = max(2, bytes.count / 16)

        if evenNulls >= requiredNulls, evenNulls > oddNulls * 4 {
            return .utf16BigEndian
        }
        if oddNulls >= requiredNulls, oddNulls > evenNulls * 4 {
            return .utf16LittleEndian
        }
        return nil
    }

    private static func isPlainText(_ text: String) -> Bool {
        !text.unicodeScalars.contains { scalar in
            scalar.value == 0 ||
                (scalar.value < 0x20 && scalar.value != 0x09 && scalar.value != 0x0A && scalar.value != 0x0D)
        }
    }

    private static func byteOrderMark(for encoding: DocumentEncoding) -> Data? {
        switch encoding {
        case .utf8:
            Data([0xEF, 0xBB, 0xBF])
        case .utf16BigEndian:
            Data([0xFE, 0xFF])
        case .utf16LittleEndian:
            Data([0xFF, 0xFE])
        case .utf32BigEndian:
            Data([0x00, 0x00, 0xFE, 0xFF])
        case .utf32LittleEndian:
            Data([0xFF, 0xFE, 0x00, 0x00])
        case .ascii, .isoLatin1:
            nil
        }
    }
}
