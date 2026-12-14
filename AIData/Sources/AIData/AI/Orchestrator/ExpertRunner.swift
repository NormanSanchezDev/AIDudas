import AICore
import AIDomain
import CoreGraphics
import Foundation
import FoundationModels

@MainActor
public protocol ExpertRunning {
    func run(
        _ request: AgentRequest,
        routing: RoutingResult,
        brainstorm: Brainstorm?,
        feedback: String?
    ) async throws -> AgentResponse
}

/// Answers a request with a fresh session configured for the chosen expert.
///
/// A new session per request keeps the context bounded: only a short history is replayed.
@MainActor
public final class ExpertRunner: ExpertRunning {
    private static let historyTurnLimit = 3
    private static let historyCharacterLimit = 300
    private static let responseTokenLimit = 2048
    private static let feedbackCharacterLimit = 300

    private let model: SystemLanguageModel

    public init(model: SystemLanguageModel = .default) {
        self.model = model
    }

    /// Writes the answer of the routed expert.
    ///
    /// - Parameter feedback: What a reviewer found missing in a previous attempt.
    public func run(
        _ request: AgentRequest,
        routing: RoutingResult,
        brainstorm: Brainstorm?,
        feedback: String?
    ) async throws -> AgentResponse {
        let notes = notes(brainstorm: brainstorm, feedback: feedback)
        do {
            return try await answer(request, routing: routing, notes: notes, toolKinds: routing.expert.toolKinds)
        } catch is LanguageModelSession.ToolCallError {
            return try await answer(request, routing: routing, notes: notes, toolKinds: [])
        }
    }

    /// One attempt with the given tools. It is repeated without them when a tool call fails.
    private func answer(
        _ request: AgentRequest,
        routing: RoutingResult,
        notes: String,
        toolKinds: [ExpertToolKind]
    ) async throws -> AgentResponse {
        let expert = routing.expert
        let collector = ArtifactCollector()
        let tools = toolKinds.map { $0.makeTool(collector: collector) }
        let instructions = """
        \(BrainstormFacilitator.persona)
        \(expert.instructions)
        \(toolKinds.map(\.instruction).joined(separator: "\n"))
        \(ResponseLanguage.instruction(for: request.prompt))
        """
        let image = try attachmentImage(for: request)
        let budget = TokenBudget(contextSize: model.contextSize)
        let fixedTokens = try await model.tokenCount(for: Instructions(instructions))
            + model.tokenCount(for: tools)

        let (prompt, promptTokens) = try await fittingPrompt(
            for: request,
            notes: notes,
            image: image,
            fixedTokens: fixedTokens,
            budget: budget
        )
        guard let responseTokens = budget.responseTokens(fixed: fixedTokens, prompt: promptTokens) else {
            throw AgentUseCaseError.promptExceedsContextLimit
        }

        let session = LanguageModelSession(model: model, tools: tools, instructions: instructions)
        let response = try await session.respond(
            to: prompt,
            options: GenerationOptions(maximumResponseTokens: min(responseTokens, Self.responseTokenLimit))
        )

        return AgentResponse(
            text: response.content,
            expert: expert,
            routingReason: routing.reason,
            artifacts: await collector.artifacts.removingCode(shownIn: response.content),
            usage: TokenUsage(
                input: response.usage.input.totalTokenCount,
                output: response.usage.output.totalTokenCount,
                contextSize: budget.contextSize
            )
        )
    }

    /// Builds the prompt with history, dropping the history when it does not fit.
    private func fittingPrompt(
        for request: AgentRequest,
        notes: String,
        image: CGImage?,
        fixedTokens: Int,
        budget: TokenBudget
    ) async throws -> (Prompt, Int) {
        let withHistory = makePrompt(for: request, notes: notes, image: image, includesHistory: true)
        let count = try await model.tokenCount(for: withHistory)
        if budget.responseTokens(fixed: fixedTokens, prompt: count) != nil {
            return (withHistory, count)
        }

        let withoutHistory = makePrompt(for: request, notes: notes, image: image, includesHistory: false)
        return (withoutHistory, try await model.tokenCount(for: withoutHistory))
    }

    private func makePrompt(
        for request: AgentRequest,
        notes: String,
        image: CGImage?,
        includesHistory: Bool
    ) -> Prompt {
        let message = includesHistory ? textWithHistory(for: request) : request.prompt
        let text = notes.isEmpty ? message : "\(message)\n\n\(notes)"
        guard let image else {
            return Prompt(text)
        }
        return Prompt {
            text
            Attachment(image)
        }
    }

    private func notes(brainstorm: Brainstorm?, feedback: String?) -> String {
        var lines: [String] = []
        if let brainstorm {
            lines.append("Goal: \(brainstorm.goal)")
            lines.append("Cover: \(brainstorm.ideas.joined(separator: "; "))")
        }
        if let feedback, !feedback.isEmpty {
            lines.append("A reviewer found this missing: \(feedback.prefix(Self.feedbackCharacterLimit))")
            lines.append("Give the complete answer again.")
        }
        return lines.joined(separator: "\n")
    }

    private func textWithHistory(for request: AgentRequest) -> String {
        let turns = request.history.suffix(Self.historyTurnLimit)
        guard !turns.isEmpty else { return request.prompt }

        let history = turns
            .map { turn in
                "User: \(turn.prompt.prefix(Self.historyCharacterLimit))\n"
                    + "You: \(turn.answer.prefix(Self.historyCharacterLimit))"
            }
            .joined(separator: "\n")
        return """
        Earlier conversation, for context only:
        \(history)

        Answer only this message:
        \(request.prompt)
        """
    }

    private func attachmentImage(for request: AgentRequest) throws -> CGImage? {
        guard let data = request.imageData else { return nil }
        guard model.capabilities.contains(.vision),
              let image = ImageDownsampler.cgImage(from: data) else {
            throw AgentUseCaseError.imageAnalysisUnavailable
        }
        return image
    }
}
