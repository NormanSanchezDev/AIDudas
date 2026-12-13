import SwiftUI

/// A run of source code with a single color.
public nonisolated struct SyntaxToken: Hashable, Sendable {
    public enum Kind: Hashable, Sendable {
        case plain
        case keyword
        case type
        case string
        case number
        case comment
    }

    public let kind: Kind
    public let text: String
}

/// A small highlighter for the languages the experts usually write.
public nonisolated enum SyntaxHighlighter {
    private struct Rules {
        var lineComment: String?
        var blockComment: (open: String, close: String)?
        var quotes: Set<Character> = ["\"", "'"]
        var keywords: Set<String> = []
        var ignoresKeywordCase = false
    }

    /// Splits `code` into colored runs. Joining their text gives back `code`.
    public static func tokens(for code: String, language: String) -> [SyntaxToken] {
        let rules = rules(for: language.lowercased())
        var tokens: [SyntaxToken] = []
        var plain = ""
        var index = code.startIndex

        func emit(_ kind: SyntaxToken.Kind, upTo end: String.Index) {
            if !plain.isEmpty {
                tokens.append(SyntaxToken(kind: .plain, text: plain))
                plain = ""
            }
            tokens.append(SyntaxToken(kind: kind, text: String(code[index..<end])))
            index = end
        }

        while index < code.endIndex {
            let character = code[index]
            let rest = code[index...]

            if let marker = rules.lineComment, rest.hasPrefix(marker) {
                emit(.comment, upTo: rest.firstIndex(of: "\n") ?? code.endIndex)
            } else if let block = rules.blockComment, rest.hasPrefix(block.open) {
                let body = code[code.index(index, offsetBy: block.open.count)...]
                emit(.comment, upTo: body.range(of: block.close)?.upperBound ?? code.endIndex)
            } else if rules.quotes.contains(character) {
                emit(.string, upTo: endOfString(in: code, from: index, quote: character))
            } else if character.isNumber {
                emit(.number, upTo: rest.firstIndex { !($0.isHexDigit || "._xXoO".contains($0)) } ?? code.endIndex)
            } else if character.isLetter || character == "_" {
                let end = rest.firstIndex { !($0.isLetter || $0.isNumber || $0 == "_") } ?? code.endIndex
                let word = String(code[index..<end])
                let lookup = rules.ignoresKeywordCase ? word.lowercased() : word
                if rules.keywords.contains(lookup) {
                    emit(.keyword, upTo: end)
                } else if character.isUppercase {
                    emit(.type, upTo: end)
                } else {
                    plain += word
                    index = end
                }
            } else {
                plain.append(character)
                index = code.index(after: index)
            }
        }

        if !plain.isEmpty {
            tokens.append(SyntaxToken(kind: .plain, text: plain))
        }
        return tokens
    }

    /// Returns `code` with one foreground color per token.
    public static func highlight(_ code: String, language: String, plainColor: Color) -> AttributedString {
        tokens(for: code, language: language).reduce(into: AttributedString()) { result, token in
            var part = AttributedString(token.text)
            part.foregroundColor = color(for: token.kind, plainColor: plainColor)
            result.append(part)
        }
    }

    private static func color(for kind: SyntaxToken.Kind, plainColor: Color) -> Color {
        switch kind {
        case .plain: plainColor
        case .keyword: .pink
        case .type: .teal
        case .string: .orange
        case .number: .purple
        case .comment: .secondary
        }
    }

    private static func endOfString(in code: String, from start: String.Index, quote: Character) -> String.Index {
        var index = code.index(after: start)
        while index < code.endIndex {
            if code[index] == "\\" {
                index = code.index(index, offsetBy: 2, limitedBy: code.endIndex) ?? code.endIndex
                continue
            }
            if code[index] == quote {
                return code.index(after: index)
            }
            if code[index] == "\n" && quote != "`" {
                return index
            }
            index = code.index(after: index)
        }
        return code.endIndex
    }

    private static func rules(for language: String) -> Rules {
        let cStyle = (open: "/*", close: "*/")
        switch language {
        case "swift":
            return Rules(lineComment: "//", blockComment: cStyle, quotes: ["\""], keywords: swiftKeywords)
        case "kotlin", "kt", "java", "javascript", "js", "typescript", "ts", "tsx", "jsx", "c", "cpp", "go", "rust", "dart":
            return Rules(lineComment: "//", blockComment: cStyle, quotes: ["\"", "'", "`"], keywords: curlyKeywords)
        case "python", "py", "ruby", "bash", "sh", "shell", "zsh", "yaml", "yml":
            return Rules(lineComment: "#", keywords: scriptKeywords)
        case "sql":
            return Rules(lineComment: "--", blockComment: cStyle, keywords: sqlKeywords, ignoresKeywordCase: true)
        case "html", "xml":
            return Rules(blockComment: (open: "<!--", close: "-->"))
        case "css":
            return Rules(blockComment: cStyle)
        case "json":
            return Rules(quotes: ["\""], keywords: ["true", "false", "null"])
        default:
            return Rules()
        }
    }

    private static let swiftKeywords: Set<String> = [
        "actor", "as", "async", "await", "break", "case", "catch", "class", "continue", "default", "defer",
        "do", "else", "enum", "extension", "false", "final", "for", "func", "guard", "if", "import", "in",
        "init", "is", "let", "nil", "private", "protocol", "public", "return", "self", "Self", "some",
        "static", "struct", "switch", "throw", "throws", "true", "try", "var", "where", "while"
    ]

    private static let curlyKeywords: Set<String> = [
        "abstract", "as", "async", "await", "break", "case", "catch", "class", "const", "continue", "data",
        "default", "defer", "do", "else", "enum", "export", "extends", "false", "final", "fn", "for", "from",
        "fun", "func", "function", "go", "if", "impl", "implements", "import", "in", "interface", "is",
        "let", "mut", "new", "null", "object", "override", "package", "private", "protected", "public",
        "return", "sealed", "static", "struct", "suspend", "switch", "this", "throw", "true", "try",
        "type", "val", "var", "void", "when", "while", "yield"
    ]

    private static let scriptKeywords: Set<String> = [
        "and", "as", "async", "await", "break", "case", "class", "continue", "def", "do", "done", "elif",
        "else", "end", "esac", "except", "export", "False", "fi", "finally", "for", "from", "function",
        "if", "import", "in", "is", "lambda", "local", "None", "not", "or", "pass", "raise", "return",
        "then", "True", "try", "while", "with", "yield"
    ]

    private static let sqlKeywords: Set<String> = [
        "and", "as", "by", "create", "delete", "desc", "distinct", "from", "group", "having", "in",
        "insert", "into", "is", "join", "left", "limit", "not", "null", "on", "or", "order", "primary",
        "select", "set", "table", "update", "values", "where"
    ]
}
