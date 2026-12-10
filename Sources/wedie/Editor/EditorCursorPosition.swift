import Foundation

struct EditorCursorPosition: Equatable {
    let line: Int
    let column: Int

    init(line: Int = 1, column: Int = 1) {
        self.line = line
        self.column = column
    }

    init(utf16Location location: Int, in text: String) {
        let string = text as NSString
        let boundedLocation = min(max(location, 0), string.length)
        let prefix = string.substring(to: boundedLocation)
        let lastLine = prefix.components(separatedBy: "\n").last ?? ""

        line = prefix.reduce(into: 1) { count, character in
            if character == "\n" {
                count += 1
            }
        }
        column = lastLine.count + 1
    }
}
