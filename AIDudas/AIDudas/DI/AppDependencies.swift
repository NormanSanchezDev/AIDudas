//
//  AppDependencies.swift
//  AIDudas
//
//  Created by Norman Sánchez on 13/12/26.
//

import SwiftUI

@MainActor
public final class AppDependencies {

    public let router: AppRouter
    private let orchestrator: any GenerativeOrchestrating
    private let agentUseCase: any AgentUseCase

    public init(
        router: AppRouter,
        orchestrator: (any GenerativeOrchestrating)? = nil,
        agentUseCase: (any AgentUseCase)? = nil
    ) {
        let resolvedOrchestrator = orchestrator ?? GenerativeOrchestrator()
        self.router = router
        self.orchestrator = resolvedOrchestrator
        self.agentUseCase = agentUseCase ?? AgentUseCaseImpl(orchestrator: resolvedOrchestrator)
    }

    /// The conversation shared by the chat and the response detail screens.
    public private(set) lazy var chatViewModel: ChatViewModel = makeChatViewModel()

    public func makeRootViewModel() -> RootViewModel {
        RootViewModel(router: router)
    }

    public func makeChatViewModel() -> ChatViewModel {
        ChatViewModel(
            router: router,
            agentUseCase: agentUseCase
        )
    }
}
