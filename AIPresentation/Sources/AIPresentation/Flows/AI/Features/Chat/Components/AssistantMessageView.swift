import AIDomain
import AIDesign
import SwiftUI

/// The bubble of an expert answer: preview, artifacts and a link to the full response.
public struct AssistantMessageView: View {
    @Environment(\.aiTheme) private var theme

    private let message: ChatMessage
    private let onCreateImage: (URL, AgentArtifact) -> Void
    private let onShowMore: () -> Void

    public init(
        message: ChatMessage,
        onCreateImage: @escaping (URL, AgentArtifact) -> Void,
        onShowMore: @escaping () -> Void
    ) {
        self.message = message
        self.onCreateImage = onCreateImage
        self.onShowMore = onShowMore
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let expert = message.response?.expert {
                ExpertBadge(expert: expert)
            }

            MarkdownContentView(markdown: message.content, isPreview: true)

            ForEach(message.response?.artifacts ?? []) { artifact in
                preview(of: artifact)
            }

            if message.response != nil {
                Button(action: onShowMore) {
                    Label("chat.action.showMore", systemImage: "arrow.up.right")
                        .font(theme.typography.callout.weight(.semibold))
                }
                .buttonStyle(.borderless)
                .accessibilityIdentifier("chat.showMore")
            }
        }
    }

    @ViewBuilder
    private func preview(of artifact: AgentArtifact) -> some View {
        switch artifact.kind {
        case .code(let language):
            CodeBlockView(code: artifact.content, language: language, title: artifact.title, lineLimit: 8)
        case .image:
            ImageArtifactView(artifact: artifact) { url in
                onCreateImage(url, artifact)
            }
        case .document:
            Label(artifact.title, systemImage: "doc.richtext")
                .font(theme.typography.callout)
                .foregroundStyle(theme.colors.textPrimary)
        }
    }
}

/// The name and symbol of the expert that answered.
public struct ExpertBadge: View {
    @Environment(\.aiTheme) private var theme

    private let expert: ExpertKind

    public init(expert: ExpertKind) {
        self.expert = expert
    }

    public var body: some View {
        Label(LocalizedStringKey(expert.titleKey), systemImage: expert.symbolName)
            .font(theme.typography.caption)
            .foregroundStyle(theme.colors.primary)
    }
}

private extension ExpertKind {
    /// Localization key of the name shown in the chat.
    var titleKey: String {
        "expert.\(rawValue)"
    }

    /// SF Symbol shown next to the expert name.
    var symbolName: String {
        switch self {
        case .marketing: "megaphone"
        case .design: "paintpalette"
        case .business: "briefcase"
        case .technical: "chevron.left.forwardslash.chevron.right"
        case .qa: "checkmark.seal"
        case .imageAnalyzer: "eye"
        case .copywriter: "pencil.line"
        }
    }
}
