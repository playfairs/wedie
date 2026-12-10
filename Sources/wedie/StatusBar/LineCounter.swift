enum LineCounter {
    static func count(in text: String) -> Int {
        text.reduce(into: 1) { count, character in
            if character == "\n" {
                count += 1
            }
        }
    }
}
