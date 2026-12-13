import Foundation

/// A block of Markdown as the chat draws it.
public nonisolated enum MarkdownBlock: Hashable, Sendable {
    case heading(level: Int, text: String)
    case listItem(marker: String, text: String)
    case code(language: String, code: String)
    case paragraph(String)
}

/// Splits Markdown into blocks. Inline styles are left for `AttributedString`.
public nonisolated enum MarkdownParser {
    private static let fence = "```"

    /// Parses `markdown`. A code fence that never closes keeps everything after it as code.
    public static func blocks(from markdown: String) -> [MarkdownBlock] {
        var blocks: [MarkdownBlock] = []
        var paragraph: [String] = []
        var code: [String] = []
        var language: String?

        func flushParagraph() {
            guard !paragraph.isEmpty else { return }
            blocks.append(.paragraph(paragraph.joined(separator: "\n")))
            paragraph = []
        }

        for line in markdown.components(separatedBy: "\n") {
            let trimmed = line.trimmingCharacters(in: .whitespaces)

            if let openLanguage = language {
                if trimmed.hasPrefix(fence) {
                    blocks.append(.code(language: openLanguage, code: code.joined(separator: "\n")))
                    code = []
                    language = nil
                } else {
                    code.append(line)
                }
            } else if trimmed.hasPrefix(fence) {
                flushParagraph()
                language = String(trimmed.dropFirst(fence.count))
                    .trimmingCharacters(in: .whitespaces)
                    .lowercased()
            } else if trimmed.isEmpty {
                flushParagraph()
            } else if let heading = heading(from: trimmed) {
                flushParagraph()
                blocks.append(heading)
            } else if let item = listItem(from: trimmed) {
                flushParagraph()
                blocks.append(item)
            } else {
                paragraph.append(line)
            }
        }

        if let language {
            blocks.append(.code(language: language, code: code.joined(separator: "\n")))
        }
        flushParagraph()
        return blocks
    }

    private static func heading(from line: String) -> MarkdownBlock? {
        let level = line.prefix { $0 == "#" }.count
        guard (1...6).contains(level), line.dropFirst(level).first == " " else { return nil }
        return .heading(level: level, text: String(line.dropFirst(level + 1)))
    }

    private static func listItem(from line: String) -> MarkdownBlock? {
        if line.hasPrefix("- ") || line.hasPrefix("* ") {
            return .listItem(marker: "•", text: String(line.dropFirst(2)))
        }

        let digits = line.prefix { $0.isNumber }
        let rest = line.dropFirst(digits.count)
        guard !digits.isEmpty, rest.hasPrefix(". ") else { return nil }
        return .listItem(marker: "\(digits).", text: String(rest.dropFirst(2)))
    }
}
