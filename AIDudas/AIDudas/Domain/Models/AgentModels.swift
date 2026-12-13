import Foundation

/// A previous exchange, used to give an expert short conversational context.
public nonisolated struct ConversationTurn: Hashable, Sendable {
    public let prompt: String
    public let answer: String

    public init(prompt: String, answer: String) {
        self.prompt = prompt
        self.answer = answer
    }
}

/// Everything the orchestrator needs to answer one user message.
public nonisolated struct AgentRequest: Hashable, Sendable {
    public let prompt: String
    public let imageData: Data?
    public let history: [ConversationTurn]

    public init(prompt: String, imageData: Data? = nil, history: [ConversationTurn] = []) {
        self.prompt = prompt
        self.imageData = imageData
        self.history = history
    }
}

/// A piece of generated output that is shown apart from the explanation.
public nonisolated struct AgentArtifact: Identifiable, Hashable, Sendable {
    public enum Kind: Hashable, Sendable {
        case code(language: String)
        case image
        case document
    }

    public let id: UUID
    public let kind: Kind
    public let title: String
    /// Source code, Markdown body or image concept, depending on ``kind``.
    public let content: String
    public var fileURL: URL?

    public init(
        id: UUID = UUID(),
        kind: Kind,
        title: String,
        content: String,
        fileURL: URL? = nil
    ) {
        self.id = id
        self.kind = kind
        self.title = title
        self.content = content
        self.fileURL = fileURL
    }
}

extension [AgentArtifact] {
    /// Drops code artifacts that the explanation already shows in a fenced block.
    ///
    /// Small models often write the code and also send it through a tool.
    public nonisolated func removingCode(shownIn markdown: String) -> [AgentArtifact] {
        let shown = MarkdownParser.blocks(from: markdown).compactMap { block in
            if case .code(_, let code) = block {
                code.filter { !$0.isWhitespace }
            } else {
                nil
            }
        }
        return filter { artifact in
            guard case .code = artifact.kind else { return true }
            let content = artifact.content.filter { !$0.isWhitespace }
            return !shown.contains { $0.contains(content) }
        }
    }
}

/// Tokens consumed by the expert that produced a response.
public nonisolated struct TokenUsage: Hashable, Sendable {
    public let input: Int
    public let output: Int
    public let contextSize: Int

    public init(input: Int, output: Int, contextSize: Int) {
        self.input = input
        self.output = output
        self.contextSize = contextSize
    }
}

/// The facilitator's refinement of a request.
public nonisolated struct Brainstorm: Hashable, Sendable {
    public let goal: String
    public let ideas: [String]

    public init(goal: String, ideas: [String]) {
        self.goal = goal
        self.ideas = ideas
    }
}

/// The reviewer's verdict on an answer.
public nonisolated struct Validation: Hashable, Sendable {
    public let isComplete: Bool
    public let feedback: String

    public init(isComplete: Bool, feedback: String = "") {
        self.isComplete = isComplete
        self.feedback = feedback
    }
}

/// The answer of an expert together with its artifacts and routing details.
public nonisolated struct AgentResponse: Hashable, Sendable {
    public let text: String
    public let expert: ExpertKind
    public let routingReason: String
    public var artifacts: [AgentArtifact]
    public let usage: TokenUsage?
    public var brainstorm: Brainstorm?
    public var validation: Validation?
    /// Whether the expert rewrote the answer after the review.
    public var wasRevised = false

    public init(
        text: String,
        expert: ExpertKind,
        routingReason: String = "",
        artifacts: [AgentArtifact] = [],
        usage: TokenUsage? = nil
    ) {
        self.text = text
        self.expert = expert
        self.routingReason = routingReason
        self.artifacts = artifacts
        self.usage = usage
    }
}
