//
//  ChatViewModel.swift
//  AIDudas
//
//  Created by Norman Sánchez on 12/12/26.
//

import Observation
import SwiftUI


public struct ResponseGenerative {
    let message: String
}

public struct ChatUIModel {
    let prompt: Binding<String>
    
    public init() {
        self.prompt = .constant("")
    }
}

@MainActor
@Observable
public final class ChatViewModel {
    
    public private(set) var uiState: ChatUIModel = .init()
    
    let router: AppRouter
    let agentUseCase: AgentUseCase
    
    public init(router: AppRouter, agentUseCase: AgentUseCase) {
        self.router = router
        self.agentUseCase = agentUseCase
    }
    
    public func generate() async throws -> Void {
        
        let response = try await agentUseCase.generate(prompt: uiState.prompt.wrappedValue)
    
        print(response)
    }
    
}
