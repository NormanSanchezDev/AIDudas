import AICore
import AIDesign
import SwiftUI

/// Draws Markdown, formatting code blocks by language.
public struct MarkdownContentView: View {
    @Environment(\.aiTheme) private var theme

    private let blocks: [MarkdownBlock]
    private let isPreview: Bool

    /// - Parameter isPreview: Shows only the first blocks and lines, as the chat does.
    public init(markdown: String, isPreview: Bool = false) {
        let parsed = MarkdownParser.blocks(from: markdown)
        self.blocks = isPreview ? Array(parsed.prefix(6)) : parsed
        self.isPreview = isPreview
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(Array(blocks.enumerated()), id: \.offset) { _, block in
                view(for: block)
            }
        }
    }

    @ViewBuilder
    private func view(for block: MarkdownBlock) -> some View {
        switch block {
        case .heading(let level, let text):
            inline(text)
                .font(level == 1 ? theme.typography.title3 : theme.typography.headline)
        case .listItem(let marker, let text):
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(verbatim: marker)
                    .font(theme.typography.body)
                inline(text)
                    .font(theme.typography.body)
            }
        case .code(let language, let code):
            CodeBlockView(code: code, language: language, lineLimit: isPreview ? 8 : nil)
        case .paragraph(let text):
            inline(text)
                .font(theme.typography.body)
                .lineLimit(isPreview ? 10 : nil)
        }
    }

    private func inline(_ text: String) -> some View {
        let options = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        let styled = (try? AttributedString(markdown: text, options: options)) ?? AttributedString(text)
        return Text(styled)
            .foregroundStyle(theme.colors.textPrimary)
            .textSelection(.enabled)
    }
}
