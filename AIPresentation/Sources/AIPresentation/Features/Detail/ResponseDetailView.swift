import AIDesign
import AIDomain
import SwiftUI

/// Full screen with every detail of one expert answer.
public struct ResponseDetailView: View {
    @Environment(\.aiTheme) private var theme

    private let viewModel: ChatViewModel
    private let messageID: UUID

    public init(viewModel: ChatViewModel, messageID: UUID) {
        self.viewModel = viewModel
        self.messageID = messageID
    }

    public var body: some View {
        ScrollView {
            if let message, let response = message.response {
                content(for: response, in: message)
                    .padding(16)
            } else {
                ContentUnavailableView("detail.unavailable", systemImage: "questionmark.bubble")
            }
        }
        .background {
            theme.colors.background
                .ignoresSafeArea()
        }
        .navigationTitle("detail.title")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var message: ChatMessage? {
        viewModel.messages.first { $0.id == messageID }
    }

    private func content(for response: AgentResponse, in message: ChatMessage) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            summary(of: response)

            if let brainstorm = response.brainstorm {
                brainstormSection(brainstorm)
            }

            MarkdownContentView(markdown: response.text)

            ForEach(response.artifacts) { artifact in
                switch artifact.kind {
                case .code(let language):
                    CodeBlockView(code: artifact.content, language: language, title: artifact.title)
                case .image:
                    ImageArtifactView(artifact: artifact) { url in
                        viewModel.attachImage(at: url, to: artifact.id, in: message.id)
                    }
                case .document:
                    DocumentArtifactView(artifact: artifact)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func brainstormSection(_ brainstorm: Brainstorm) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("detail.brainstorm")
                .font(theme.typography.headline)
            Text(brainstorm.goal)
                .font(theme.typography.callout)
            ForEach(Array(brainstorm.ideas.enumerated()), id: \.offset) { _, idea in
                Text(verbatim: "• \(idea)")
                    .font(theme.typography.footnote)
                    .foregroundStyle(theme.colors.textSecondary)
            }
        }
        .foregroundStyle(theme.colors.textPrimary)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func validationKey(for response: AgentResponse) -> LocalizedStringKey? {
        guard let validation = response.validation else { return nil }
        if response.wasRevised { return "detail.validation.revised" }
        return validation.isComplete ? "detail.validation.complete" : "detail.validation.incomplete"
    }

    private func summary(of response: AgentResponse) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            ExpertBadge(expert: response.expert)

            if !response.routingReason.isEmpty {
                Text(response.routingReason)
                    .font(theme.typography.footnote)
                    .foregroundStyle(theme.colors.textSecondary)
            }

            if let key = validationKey(for: response) {
                Label(key, systemImage: "checkmark.shield")
                    .font(theme.typography.caption)
                    .foregroundStyle(theme.colors.primary)
            }

            if let usage = response.usage {
                Text("detail.tokens \(usage.input) \(usage.output) \(usage.contextSize)")
                    .font(theme.typography.caption)
                    .foregroundStyle(theme.colors.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(theme.colors.surfaceSubtle, in: .rect(cornerRadius: 16))
    }
}
