import Foundation

enum CodeLanguage: String, CaseIterable, Equatable, Identifiable {
    case swift = "Swift"
    case python = "Python"
    case javascript = "JavaScript"
    case typescript = "TypeScript"
    case rust = "Rust"
    case json = "JSON"
    case plainText = "Plain Text"

    var id: String { rawValue }

    init(fileExtension: String?) {
        switch fileExtension?.lowercased() {
        case "swift":
            self = .swift
        case "py", "pyw":
            self = .python
        case "js", "jsx", "mjs", "cjs":
            self = .javascript
        case "ts", "tsx":
            self = .typescript
        case "rs":
            self = .rust
        case "json":
            self = .json
        default:
            self = .plainText
        }
    }

    var keywords: Set<String> {
        switch self {
        case .swift:
            Set("actor async await break case catch class continue default defer do else enum extension fallthrough false for func guard if import in init inout internal let nil open operator private protocol public repeat return self static struct subscript super switch throw throws true try typealias var where while".split(separator: " ").map(String.init))
        case .python:
            Set("and as assert async await break class continue def del elif else except False finally for from global if import in is lambda None nonlocal not or pass raise return True try while with yield".split(separator: " ").map(String.init))
        case .javascript, .typescript:
            Set("async await break case catch class const continue debugger default delete do else export extends false finally for from function if import in instanceof let new null of return static super switch this throw true try typeof var void while yield interface type implements public private readonly".split(separator: " ").map(String.init))
        case .rust:
            Set("as async await break const continue crate dyn else enum extern false fn for if impl in let loop match mod move mut pub ref return self Self static struct super trait true type unsafe use where while".split(separator: " ").map(String.init))
        case .json:
            ["true", "false", "null"]
        case .plainText:
            []
        }
    }

    var declarationKeywords: Set<String> {
        switch self {
        case .swift:
            ["actor", "class", "enum", "func", "let", "protocol", "struct", "typealias", "var"]
        case .python:
            ["class", "def"]
        case .javascript, .typescript:
            ["class", "const", "function", "interface", "let", "type", "var"]
        case .rust:
            ["const", "enum", "fn", "let", "mod", "static", "struct", "trait", "type"]
        case .json, .plainText:
            []
        }
    }

    var lineCommentPrefixes: [String] {
        switch self {
        case .swift, .javascript, .typescript, .rust:
            ["//"]
        case .python:
            ["#"]
        case .json, .plainText:
            []
        }
    }

    var supportsBlockComments: Bool {
        [.swift, .javascript, .typescript, .rust].contains(self)
    }

    var supportsNestedBlockComments: Bool {
        self == .swift
    }

    var stringDelimiters: Set<unichar> {
        switch self {
        case .swift, .json:
            [34]
        case .python, .rust:
            [34, 39]
        case .javascript, .typescript:
            [34, 39, 96]
        case .plainText:
            []
        }
    }

    var supportsTripleQuotedStrings: Bool {
        self == .swift || self == .python
    }
}
