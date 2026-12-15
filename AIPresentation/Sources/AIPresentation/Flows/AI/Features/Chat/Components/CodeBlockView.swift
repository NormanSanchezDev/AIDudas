import AICore
import AIDesign
import SwiftUI

/// Source code with its language, syntax colors and a share button, whose sheet offers Copy.
public struct CodeBlockView: View {
    @Environment(\.aiTheme) private var theme

    private let code: String
    private let language: String
    private let title: String?
    private let lineLimit: Int?

    public init(code: String, language: String, title: String? = nil, lineLimit: Int? = nil) {
        self.code = code
        self.language = language
        self.title = title
        self.lineLimit = lineLimit
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            Divider()
            ScrollView(.horizontal) {
                Text(SyntaxHighlighter.highlight(visibleCode, language: language, plainColor: theme.colors.textPrimary))
                    .font(.system(.footnote, design: .monospaced))
                    .textSelection(.enabled)
                    .padding(12)
            }
        }
        .background(theme.colors.surface, in: .rect(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(theme.colors.border, lineWidth: 1)
        }
    }

    private var header: some View {
        HStack {
            Text(title ?? (language.isEmpty ? "code" : language))
                .font(theme.typography.caption)
                .foregroundStyle(theme.colors.textSecondary)

            Spacer()

            ShareLink(item: code) {
                Label("chat.action.shareCode", systemImage: "square.and.arrow.up")
                    .labelStyle(.iconOnly)
                    .font(theme.typography.caption)
            }
            .buttonStyle(.borderless)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    private var visibleCode: String {
        guard let lineLimit else { return code }
        let lines = code.components(separatedBy: "\n")
        guard lines.count > lineLimit else { return code }
        return lines.prefix(lineLimit).joined(separator: "\n") + "\n…"
    }
}

private extension SyntaxHighlighter {
    /// Returns `code` with one foreground color per token.
    static func highlight(_ code: String, language: String, plainColor: Color) -> AttributedString {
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
}
