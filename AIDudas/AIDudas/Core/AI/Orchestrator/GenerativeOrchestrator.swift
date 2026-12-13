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

/// Runs every request through four stages: the analyst (``OrchestratorExpert``), a brainstorm,
/// the specialist and a validator.
@MainActor
public final class GenerativeOrchestrator: GenerativeOrchestrating {

    private let model: SystemLanguageModel
    private let router: any ExpertRouting
    private let runner: any ExpertRunning
    private let facilitator: any Brainstorming
    private let validator: any ResponseValidating

    public init(
        model: SystemLanguageModel = .default,
        router: (any ExpertRouting)? = nil,
        runner: (any ExpertRunning)? = nil,
        facilitator: (any Brainstorming)? = nil,
        validator: (any ResponseValidating)? = nil
    ) {
        self.model = model
        self.router = router ?? OrchestratorExpert(model: model)
        self.runner = runner ?? ExpertRunner(model: model)
        self.facilitator = facilitator ?? BrainstormFacilitator(model: model)
        self.validator = validator ?? ResponseValidator(model: model)
    }

    public func generate(_ request: AgentRequest) async throws -> AgentResponse {
        do {
            let routing = try await router.route(request)
            guard routing.isUnderstandable else {
                throw AgentUseCaseError.unintelligiblePrompt
            }
            let request = routing.needsContext
                ? request
                : AgentRequest(prompt: request.prompt, imageData: request.imageData)
            let brainstorm = try await facilitator.brainstorm(request, routing: routing)
            let draft = try await runner.run(request, routing: routing, brainstorm: brainstorm, feedback: nil)
            return try await reviewed(draft, for: request, routing: routing, brainstorm: brainstorm)
        } catch let error as LanguageModelError {
            throw AgentUseCaseError(modelError: error)
        }
    }

    /// Validates the draft and lets the expert rewrite it once when it is incomplete.
    ///
    /// The draft is kept when the rewrite fails.
    private func reviewed(
        _ draft: AgentResponse,
        for request: AgentRequest,
        routing: RoutingResult,
        brainstorm: Brainstorm?
    ) async throws -> AgentResponse {
        let validation = try await validator.validate(request, brainstorm: brainstorm, response: draft)
        var response = draft

        if let validation, !validation.isComplete {
            do {
                response = try await runner.run(
                    request,
                    routing: routing,
                    brainstorm: brainstorm,
                    feedback: validation.feedback
                )
                response.wasRevised = true
            } catch is CancellationError {
                throw CancellationError()
            } catch {
                response = draft
            }
        }

        response.brainstorm = brainstorm
        response.validation = validation
        return response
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
