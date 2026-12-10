import SwiftUI
import UniformTypeIdentifiers

struct WedieDocument: FileDocument {
    var text = ""
    var encoding = DocumentEncoding.utf8
    var lineEnding = LineEnding.lf
    var byteOrderMarkEncoding: DocumentEncoding?

    static var readableContentTypes: [UTType] { [.plainText] }
    static var writableContentTypes: [UTType] { [.plainText] }
    static var autosavesInPlace: Bool { true }

    init(encoding: DocumentEncoding = .utf8, lineEnding: LineEnding = .lf) {
        self.encoding = encoding
        self.lineEnding = lineEnding
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            throw DocumentStorageError.unreadableFile
        }

        let contents = try DocumentStorage.decode(data)
        text = contents.text
        encoding = contents.encoding
        lineEnding = contents.lineEnding
        byteOrderMarkEncoding = contents.byteOrderMarkEncoding
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        let data = try DocumentStorage.encode(
            text,
            encoding: encoding,
            lineEnding: lineEnding,
            byteOrderMarkEncoding: byteOrderMarkEncoding
        )
        return FileWrapper(regularFileWithContents: data)
    }
}
