//
//  GenerativeOrchestrator.swift
//  AIDudas
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation
import FoundationModels

@MainActor
public final class GenerativeOrchestrator {
    
    let session: LanguageModelSession = LanguageModelSession()
    let model = SystemLanguageModel()
    
    public init() {
        
    }
    
    public func generate(prompt: String) async throws -> String {
        let response = try await session.respond(to: prompt)
        return response.content
    }
    
    public func tokenCount(prompt: String) async throws -> Int {
        let count = try await model.tokenCount(for: prompt)
        return count
    }
    
    public func isValid(prompt: String) async throws -> Bool {
        let contextSize = model.contextSize
        print("Model context size: \(contextSize)")
        let isValid = try await tokenCount(prompt: prompt) >= contextSize
        return !isValid
    }
    
}
