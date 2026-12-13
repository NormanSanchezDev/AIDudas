//
//  AgentUseCase.swift
//  AIDudas
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation

public enum AgentUseCaseError: LocalizedError, Equatable {
    case emptyPrompt
    case promptExceedsContextLimit
    case unintelligiblePrompt
    case imageAnalysisUnavailable
    case unsupportedLanguage
    case blockedByGuardrail
    case generationFailed

    public var errorDescription: String? {
        switch self {
        case .emptyPrompt:
            String(localized: "chat.error.emptyPrompt")
        case .promptExceedsContextLimit:
            String(localized: "chat.error.promptTooLong")
        case .unintelligiblePrompt:
            String(localized: "chat.error.unintelligible")
        case .imageAnalysisUnavailable:
            String(localized: "chat.error.imageUnavailable")
        case .unsupportedLanguage:
            String(localized: "chat.error.unsupportedLanguage")
        case .blockedByGuardrail:
            String(localized: "chat.error.blocked")
        case .generationFailed:
            String(localized: "chat.error.generationFailed")
        }
    }
}

@MainActor
public protocol AgentUseCase {
    func generate(_ request: AgentRequest) async throws -> AgentResponse
}
