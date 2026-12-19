import Foundation

struct CodeSyntaxToken: Equatable {
    enum Kind: Equatable {
        case keyword
        case declaration
        case function
        case property
        case typeName
        case string
        case comment
        case number
    }

    let range: NSRange
    let kind: Kind
}

enum CodeSyntaxHighlighter {
    static func tokens(in source: String, language: CodeLanguage) -> [CodeSyntaxToken] {
        let text = source as NSString
        var tokens: [CodeSyntaxToken] = []
        var index = 0
        var expectsDeclaration = false
        var declarationKind: CodeSyntaxToken.Kind = .declaration
        var memberAccessPending = false

        while index < text.length {
            let character = text.character(at: index)

            if isWhitespace(character) {
                index += 1
                continue
            }

            if language == .swift, character == 35 {
                let start = index
                while index < text.length, text.character(at: index) == 35 {
                    index += 1
                }
                let hashCount = index - start
                if index < text.length, text.character(at: index) == 34 {
                    let quoteLength = stringDelimiterLength(at: index, in: text, language: language)
                    index = scanString(
                        in: text,
                        quoteAt: index,
                        quoteLength: quoteLength,
                        rawHashCount: hashCount
                    )
                    tokens.append(token(.string, from: start, to: index))
                    expectsDeclaration = false
                    memberAccessPending = false
                    continue
                }
                index = start
            }

            if let prefix = language.lineCommentPrefixes.first(where: {
                matches($0, in: text, at: index)
            }) {
                let start = index
                index += prefix.utf16.count
                while index < text.length, !isLineBreak(text.character(at: index)) {
                    index += 1
                }
                tokens.append(token(.comment, from: start, to: index))
                continue
            }

            if language.supportsBlockComments, matches("/*", in: text, at: index) {
                let start = index
                index += 2
                var depth = 1
                while index < text.length, depth > 0 {
                    if language.supportsNestedBlockComments, matches("/*", in: text, at: index) {
                        depth += 1
                        index += 2
                    } else if matches("*/", in: text, at: index) {
                        depth -= 1
                        index += 2
                    } else {
                        index += 1
                    }
                }
                tokens.append(token(.comment, from: start, to: index))
                continue
            }

            if language.stringDelimiters.contains(character) {
                if character == 39, language == .rust, !isRustCharacterLiteral(in: text, at: index) {
                    expectsDeclaration = false
                    index += 1
                    while index < text.length, isIdentifierContinuation(text.character(at: index)) {
                        index += 1
                    }
                    continue
                }

                let start = index
                let quoteLength = stringDelimiterLength(
                    at: index,
                    in: text,
                    language: language
                )
                index = scanString(
                    in: text,
                    quoteAt: index,
                    quoteLength: quoteLength,
                    rawHashCount: 0
                )
                tokens.append(token(.string, from: start, to: index))
                expectsDeclaration = false
                memberAccessPending = false
                continue
            }

            if isDigit(character) {
                let start = index
                index = scanNumber(in: text, from: index)
                tokens.append(token(.number, from: start, to: index))
                expectsDeclaration = false
                memberAccessPending = false
                continue
            }

            if isIdentifierStart(character) {
                let start = index
                index += 1
                while index < text.length, isIdentifierContinuation(text.character(at: index)) {
                    index += 1
                }

                let word = text.substring(with: NSRange(location: start, length: index - start))
                if expectsDeclaration && !memberAccessPending {
                    tokens.append(token(declarationKind, from: start, to: index))
                    expectsDeclaration = false
                } else if memberAccessPending {
                    if !language.keywords.contains(word) {
                        let kind: CodeSyntaxToken.Kind = isFunctionCall(in: text, after: index)
                            ? .function
                            : .property
                        tokens.append(token(kind, from: start, to: index))
                    }
                } else if language.declarationKeywords.contains(word) {
                    tokens.append(token(.keyword, from: start, to: index))
                    expectsDeclaration = true
                    declarationKind = isFunctionDeclaration(word, in: language)
                        ? .function
                        : .declaration
                } else if language.keywords.contains(word) {
                    tokens.append(token(.keyword, from: start, to: index))
                } else if word.first?.isUppercase == true {
                    tokens.append(token(.typeName, from: start, to: index))
                } else if isFunctionCall(in: text, after: index) {
                    tokens.append(token(.function, from: start, to: index))
                }
                memberAccessPending = false
                continue
            }

            expectsDeclaration = false
            memberAccessPending = character == 46
            index += 1
        }

        return tokens
    }

    private static func token(_ kind: CodeSyntaxToken.Kind, from start: Int, to end: Int) -> CodeSyntaxToken {
        CodeSyntaxToken(range: NSRange(location: start, length: end - start), kind: kind)
    }

    private static func isFunctionDeclaration(_ word: String, in language: CodeLanguage) -> Bool {
        switch language {
        case .swift:
            word == "func"
        case .python:
            word == "def"
        case .javascript, .typescript:
            word == "function"
        case .rust:
            word == "fn"
        case .json, .plainText:
            false
        }
    }

    private static func isFunctionCall(in text: NSString, after index: Int) -> Bool {
        var next = index
        while next < text.length, [32, 9].contains(text.character(at: next)) {
            next += 1
        }
        return next < text.length && text.character(at: next) == 40
    }

    private static func stringDelimiterLength(
        at index: Int,
        in text: NSString,
        language: CodeLanguage
    ) -> Int {
        guard language.supportsTripleQuotedStrings,
              matches(String(repeating: String(decoding: [text.character(at: index)], as: UTF16.self), count: 3),
                      in: text,
                      at: index) else {
            return 1
        }
        return 3
    }

    private static func scanString(
        in text: NSString,
        quoteAt quoteIndex: Int,
        quoteLength: Int,
        rawHashCount: Int
    ) -> Int {
        let delimiter = String(decoding: [text.character(at: quoteIndex)], as: UTF16.self)
        let quotes = String(repeating: delimiter, count: quoteLength)
        let hashes = String(repeating: "#", count: rawHashCount)
        var index = quoteIndex + quoteLength

        while index < text.length {
            if rawHashCount == 0, text.character(at: index) == 92 {
                index = min(index + 2, text.length)
                continue
            }

            if rawHashCount > 0,
               text.character(at: index) == 92,
               matches(hashes, in: text, at: index + 1),
               matches(quotes, in: text, at: index + 1 + rawHashCount) {
                index += 1 + rawHashCount + quoteLength
                continue
            }

            if matches(quotes, in: text, at: index) {
                let closingIndex = index + quoteLength
                if rawHashCount == 0 {
                    return closingIndex
                }
                if matches(hashes, in: text, at: closingIndex) {
                    return closingIndex + rawHashCount
                }
            }
            index += 1
        }

        return text.length
    }

    private static func isRustCharacterLiteral(in text: NSString, at index: Int) -> Bool {
        let contentStart = index + 1
        guard contentStart < text.length, !isLineBreak(text.character(at: contentStart)) else {
            return false
        }

        if text.character(at: contentStart) == 92 {
            var closingQuote = contentStart + 1
            while closingQuote < text.length,
                  closingQuote <= contentStart + 12,
                  !isLineBreak(text.character(at: closingQuote)) {
                if text.character(at: closingQuote) == 39 {
                    return true
                }
                closingQuote += 1
            }
            return false
        }

        for width in 1...2 {
            let closingQuote = contentStart + width
            if closingQuote < text.length, text.character(at: closingQuote) == 39 {
                return true
            }
        }
        return false
    }

    private static func scanNumber(in text: NSString, from start: Int) -> Int {
        var index = start
        if index + 1 < text.length, text.character(at: index) == 48 {
            let prefix = text.character(at: index + 1)
            if [88, 120, 66, 98, 79, 111].contains(prefix) {
                index += 2
                while index < text.length, isIdentifierContinuation(text.character(at: index)) {
                    index += 1
                }
                return index
            }
        }

        while index < text.length,
              isDigit(text.character(at: index)) || text.character(at: index) == 95 {
            index += 1
        }
        if index + 1 < text.length,
           text.character(at: index) == 46,
           isDigit(text.character(at: index + 1)) {
            index += 1
            while index < text.length,
                  isDigit(text.character(at: index)) || text.character(at: index) == 95 {
                index += 1
            }
        }
        if index < text.length, [69, 101].contains(text.character(at: index)) {
            var exponentIndex = index + 1
            if exponentIndex < text.length, [43, 45].contains(text.character(at: exponentIndex)) {
                exponentIndex += 1
            }
            if exponentIndex < text.length, isDigit(text.character(at: exponentIndex)) {
                index = exponentIndex + 1
                while index < text.length,
                      isDigit(text.character(at: index)) || text.character(at: index) == 95 {
                    index += 1
                }
            }
        }
        return index
    }

    private static func matches(_ value: String, in text: NSString, at index: Int) -> Bool {
        let candidate = value as NSString
        guard index + candidate.length <= text.length else {
            return false
        }
        return text.substring(with: NSRange(location: index, length: candidate.length)) == value
    }

    private static func isWhitespace(_ character: unichar) -> Bool {
        character == 32 || character == 9 || isLineBreak(character)
    }

    private static func isLineBreak(_ character: unichar) -> Bool {
        character == 10 || character == 13
    }

    private static func isDigit(_ character: unichar) -> Bool {
        (48...57).contains(character)
    }

    private static func isIdentifierStart(_ character: unichar) -> Bool {
        (65...90).contains(character) ||
            (97...122).contains(character) ||
            character == 95 ||
            character == 36
    }

    private static func isIdentifierContinuation(_ character: unichar) -> Bool {
        isIdentifierStart(character) || isDigit(character)
    }
}
