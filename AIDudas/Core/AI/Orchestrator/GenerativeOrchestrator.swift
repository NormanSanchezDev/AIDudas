//
//  GenerativeOrchestrator.swift
//  AIDudas
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation
import FoundationModels

@MainActor
public protocol GenerativeOrchestrating {
    func generate(_ request: AgentRequest) async throws -> AgentResponse
    func isValid(_ request: AgentRequest) async throws -> Bool
}

/// Analyzes a request, asks ``OrchestratorExpert`` who should answer and delegates to that expert.
@MainActor
public final class GenerativeOrchestrator: GenerativeOrchestrating {

    private let model: SystemLanguageModel
    private let router: any ExpertRouting
    private let runner: any ExpertRunning

    public init(
        model: SystemLanguageModel = .default,
        router: (any ExpertRouting)? = nil,
        runner: (any ExpertRunning)? = nil
    ) {
        self.model = model
        self.router = router ?? OrchestratorExpert(model: model)
        self.runner = runner ?? ExpertRunner(model: model)
    }

    public func generate(_ request: AgentRequest) async throws -> AgentResponse {
        do {
            let routing = try await router.route(request)
            guard routing.isUnderstandable else {
                throw AgentUseCaseError.unintelligiblePrompt
            }
            return try await runner.run(request, routing: routing)
        } catch let error as LanguageModelError {
            throw AgentUseCaseError(modelError: error)
        }
    }

    public func isValid(_ request: AgentRequest) async throws -> Bool {
        let count = try await model.tokenCount(for: request.prompt)
        let budget = TokenBudget(contextSize: model.contextSize)
        return budget.responseTokens(fixed: 0, prompt: count) != nil
    }
}

extension AgentUseCaseError {
    /// Translates a model failure into a message the user can act on.
    init(modelError: LanguageModelError) {
        switch modelError {
        case .contextSizeExceeded: self = .promptExceedsContextLimit
        case .guardrailViolation, .refusal: self = .blockedByGuardrail
        case .unsupportedLanguageOrLocale: self = .unsupportedLanguage
        default: self = .generationFailed
        }
    }
}
