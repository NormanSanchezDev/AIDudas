//
//  AppDependencies.swift
//  AIDudas
//
//  Created by Norman Sánchez on 13/12/26.
//

import SwiftUI

@MainActor
public struct AppDependencies {
    
    let router: AppRouter
    let orchestrator: GenerativeOrchestrator
    let agentUseCase: AgentUseCaseImpl
    
    public init(router: AppRouter) {
        self.router = router
        self.orchestrator = GenerativeOrchestrator()
        self.agentUseCase = AgentUseCaseImpl(generativeOrchestrator: orchestrator)
    }
    
    public func makeChatViewModel(router: AppRouter) -> ChatViewModel {
        return ChatViewModel(
            router: router,
            agentUseCase: agentUseCase
        )
    }
}
