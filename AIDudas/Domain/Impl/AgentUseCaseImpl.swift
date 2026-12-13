//
//  AgentUseCaseImpl.swift
//  AIDudas
//
//  Created by Norman Sánchez on 13/12/26.
//

public final class AgentUseCaseImpl: AgentUseCase {
    
    var orchestrator: GenerativeOrchestrator
    
    public init(generativeOrchestrator: GenerativeOrchestrator) {
        self.orchestrator = generativeOrchestrator
    }
    
    public func generate(prompt: String) async throws -> String {
        let isValid = try await orchestrator.isValid(prompt: prompt)
        if !isValid {
            return "Not valid promtt"
        }
        let response = try await orchestrator.generate(prompt: prompt)
        return response
    }
}
