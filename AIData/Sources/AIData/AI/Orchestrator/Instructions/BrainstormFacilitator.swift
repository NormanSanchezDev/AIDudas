//
//  BrainstormFacilitator.swift
//  AIDudas
//
//  Created by Norman Sánchez on 13/12/26.
//

import AIDomain
import FoundationModels

@MainActor
public protocol Brainstorming {
    func brainstorm(_ request: AgentRequest, routing: RoutingResult) async throws -> Brainstorm?
}

/// Structured notes the facilitator model fills in.
@Generable
nonisolated struct BrainstormNotes {
    @Guide(description: "What the user wants to achieve, in one sentence")
    let goal: String
    @Guide(description: "Short points a complete answer must cover", .count(3))
    let ideas: [String]
}

/// Refines a request before a specialist answers it.
@MainActor
public final class BrainstormFacilitator: Brainstorming {
    /// The voice shared by every expert.
    public nonisolated static let persona = "You are a warm, friendly facilitator who helps build iOS apps."

    private static let promptCharacterLimit = 1200
    private static let contextCharacterLimit = 200

    private let model: SystemLanguageModel

    public init(model: SystemLanguageModel = .default) {
        self.model = model
    }

    /// Returns the goal and key points, or `nil` when the notes cannot be read.
    public func brainstorm(_ request: AgentRequest, routing: RoutingResult) async throws -> Brainstorm? {
        let session = LanguageModelSession(
            model: model,
            instructions: """
            \(Self.persona)
            Brainstorm for the \(routing.expert.rawValue) expert. Do not answer the message.
            Stay close to what the user asked. Do not add features they did not ask for.
            \(ResponseLanguage.instruction(for: request.prompt))
            """
        )
        do {
            let response = try await session.respond(
                to: brainstormPrompt(for: request),
                generating: BrainstormNotes.self,
                options: GenerationOptions(samplingMode: .greedy, maximumResponseTokens: 250)
            )
            return Brainstorm(goal: response.content.goal, ideas: response.content.ideas)
        } catch let error as LanguageModelError {
            throw error
        } catch is CancellationError {
            throw CancellationError()
        } catch {
            return nil
        }
    }

    private func brainstormPrompt(for request: AgentRequest) -> String {
        var lines = ["Message: \(request.prompt.prefix(Self.promptCharacterLimit))"]
        if let previous = request.history.last {
            let context = previous.prompt.prefix(Self.contextCharacterLimit)
            lines.append("Context, only for a message that makes no sense alone: \(context)")
        }
        if request.imageData != nil {
            lines.append("A picture is attached. Do not guess what it shows.")
        }
        return lines.joined(separator: "\n")
    }
}
