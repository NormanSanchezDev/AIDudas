import Foundation
import FoundationModels

/// Which expert should answer and whether the message can be answered at all.
public nonisolated struct RoutingResult: Hashable, Sendable {
    public let expert: ExpertKind
    public let reason: String
    public let isUnderstandable: Bool

    public init(expert: ExpertKind, reason: String = "", isUnderstandable: Bool = true) {
        self.expert = expert
        self.reason = reason
        self.isUnderstandable = isUnderstandable
    }
}

@MainActor
public protocol ExpertRouting {
    func route(_ request: AgentRequest) async throws -> RoutingResult
}

/// Structured answer the router model fills in.
@Generable
nonisolated struct RoutingDecision {
    @Guide(description: "True only for keyboard mashing with no real words, such as 'sdfg hjkl'")
    let isRandomNoise: Bool
    @Guide(description: "The expert best suited for the message")
    let expert: ExpertKind
    @Guide(description: "One short sentence explaining the choice, in the language of the message")
    let reason: String
}

/// Reads a request and decides which expert receives it.
@MainActor
public final class OrchestratorExpert: ExpertRouting {
    private static let promptCharacterLimit = 1200
    private static let contextCharacterLimit = 200

    private let model: SystemLanguageModel

    public init(model: SystemLanguageModel = .default) {
        self.model = model
    }

    /// Routes a request. Attached images go straight to the image analyzer without
    /// spending a model call, and an unreadable decision falls back to the technical expert.
    public func route(_ request: AgentRequest) async throws -> RoutingResult {
        guard request.imageData == nil else {
            return RoutingResult(expert: .imageAnalyzer)
        }

        let session = LanguageModelSession(
            model: model,
            instructions: "\(instructions)\n\(ResponseLanguage.instruction(for: request.prompt))"
        )
        do {
            let response = try await session.respond(
                to: routingPrompt(for: request),
                generating: RoutingDecision.self,
                options: GenerationOptions(samplingMode: .greedy, maximumResponseTokens: 200)
            )
            let decision = response.content
            return RoutingResult(
                expert: decision.expert == .imageAnalyzer ? .design : decision.expert,
                reason: decision.reason,
                isUnderstandable: !decision.isRandomNoise
            )
        } catch let error as LanguageModelError {
            throw error
        } catch is CancellationError {
            throw CancellationError()
        } catch {
            return RoutingResult(expert: .technical)
        }
    }

    private var instructions: String {
        let experts = ExpertKind.allCases
            .map { "- \($0.rawValue): \($0.routingDescription)" }
            .joined(separator: "\n")
        return """
        You route a user message to one expert. Do not answer the message.
        Experts:
        \(experts)
        Requests to create, write or draw something are real words, never noise.
        Icons, logos and pictures go to design. Greetings go to technical.
        Tests go to qa, even when they involve code.
        Reporting or documenting a bug goes to qa. Fixing a bug goes to technical.
        A slogan or any text to be written goes to copywriter.
        Other requests for code, a view or a screen go to technical.
        """
    }

    private func routingPrompt(for request: AgentRequest) -> String {
        let message = String(request.prompt.prefix(Self.promptCharacterLimit))
        guard let previous = request.history.last else { return message }
        return """
        Previous message: \(previous.prompt.prefix(Self.contextCharacterLimit))
        Message: \(message)
        """
    }
}
