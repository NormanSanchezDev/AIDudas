import AIDomain
import Foundation
import FoundationModels

/// Which expert should answer and whether the message can be answered at all.
public nonisolated struct RoutingResult: Hashable, Sendable {
    public let expert: ExpertKind
    public let reason: String
    public let isUnderstandable: Bool
    /// Whether the message only makes sense together with the earlier conversation.
    public let needsContext: Bool

    public init(
        expert: ExpertKind,
        reason: String = "",
        isUnderstandable: Bool = true,
        needsContext: Bool = false
    ) {
        self.expert = expert
        self.reason = reason
        self.isUnderstandable = isUnderstandable
        self.needsContext = needsContext
    }
}

@MainActor
public protocol ExpertRouting {
    func route(_ request: AgentRequest) async throws -> RoutingResult
}

@Generable
nonisolated enum RoutingExpert: String {
    case marketing
    case design
    case business
    case technical
    case qa
    case imageAnalyzer
    case copywriter
}

/// Structured answer the router model fills in.
@Generable
nonisolated struct RoutingDecision {
    @Guide(description: "True only for keyboard mashing with no real words, such as 'sdfg hjkl'")
    let isRandomNoise: Bool
    @Guide(description: "True only if the message points to something said before, like 'do it in Kotlin'")
    let refersToEarlierMessage: Bool
    @Guide(description: "The expert best suited for the message")
    let expert: RoutingExpert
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
    ///
    /// The message is routed alone, so an earlier topic cannot drag it to the wrong expert.
    /// Only a follow up is routed again together with the previous message.
    public func route(_ request: AgentRequest) async throws -> RoutingResult {
        guard request.imageData == nil else {
            return RoutingResult(expert: .imageAnalyzer, needsContext: !request.history.isEmpty)
        }

        let message = String(request.prompt.prefix(Self.promptCharacterLimit))
        do {
            var decision = try await decide(message, language: request.prompt)
            var needsContext = false
            if decision.refersToEarlierMessage, let previous = request.history.last {
                needsContext = true
                let context = previous.prompt.prefix(Self.contextCharacterLimit)
                decision = try await decide(
                    "Earlier message: \(context)\nMessage to route: \(message)",
                    language: request.prompt
                )
            }
            return RoutingResult(
                expert: Self.expert(for: request.prompt, suggested: ExpertKind(rawValue: decision.expert.rawValue) ?? .technical),
                reason: decision.reason,
                isUnderstandable: needsContext || !decision.isRandomNoise,
                needsContext: needsContext
            )
        } catch let error as LanguageModelError {
            throw error
        } catch is CancellationError {
            throw CancellationError()
        } catch {
            return RoutingResult(expert: .technical, needsContext: !request.history.isEmpty)
        }
    }

    /// Corrects the choices the small router model gets wrong.
    ///
    /// Asking to report a bug reads as programming to it, and only the router may pick
    /// the image analyzer when there is a picture.
    public nonisolated static func expert(for prompt: String, suggested: ExpertKind) -> ExpertKind {
        let words = prompt.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
        let asksForReport = words.contains(/report|documenta/)
        if asksForReport && words.contains(/bug|error|fallo|crash/) {
            return .qa
        }
        return suggested == .imageAnalyzer ? .design : suggested
    }

    private func decide(_ prompt: String, language message: String) async throws -> RoutingDecision {
        let session = LanguageModelSession(
            model: model,
            instructions: "\(instructions)\n\(ResponseLanguage.instruction(for: message))"
        )
        return try await session.respond(
            to: prompt,
            generating: RoutingDecision.self,
            options: GenerationOptions(samplingMode: .greedy, maximumResponseTokens: 200)
        ).content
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
}
