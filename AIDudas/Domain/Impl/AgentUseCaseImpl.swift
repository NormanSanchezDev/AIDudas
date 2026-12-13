//
//  AgentUseCaseImpl.swift
//  AIDudas
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation

@MainActor
public final class AgentUseCaseImpl: AgentUseCase {

    private let orchestrator: any GenerativeOrchestrating

    public init(orchestrator: any GenerativeOrchestrating) {
        self.orchestrator = orchestrator
    }

    public func generate(_ request: AgentRequest) async throws -> AgentResponse {
        let validated = try validatedRequest(from: request)

        let isValid = try await orchestrator.isValid(validated)
        guard isValid else {
            throw AgentUseCaseError.promptExceedsContextLimit
        }

        return try await orchestrator.generate(validated)
    }

    /// Trims the prompt and rejects messages without words or numbers.
    ///
    /// A message with only a picture is valid and asks for its description.
    private func validatedRequest(from request: AgentRequest) throws -> AgentRequest {
        var prompt = request.prompt.trimmingCharacters(in: .whitespacesAndNewlines)

        if prompt.isEmpty {
            guard request.imageData != nil else {
                throw AgentUseCaseError.emptyPrompt
            }
            prompt = String(localized: "chat.prompt.describeImage")
        }

        guard prompt.contains(where: { $0.isLetter || $0.isNumber }) else {
            throw AgentUseCaseError.unintelligiblePrompt
        }

        return AgentRequest(prompt: prompt, imageData: request.imageData, history: request.history)
    }
}
