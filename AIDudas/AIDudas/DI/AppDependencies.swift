//
//  AppDependencies.swift
//  AIDudas
//
//  Created by Norman Sánchez on 13/12/26.
//

import AIData
import AIDomain
import AIPresentation

@MainActor
final class AppDependencies {
    let router: AppRouter
    private let agentUseCase: any AgentUseCase

    init(router: AppRouter, agentUseCase: (any AgentUseCase)? = nil) {
        self.router = router
        self.agentUseCase = agentUseCase ?? AgentUseCaseImpl(orchestrator: GenerativeOrchestrator())
    }

    /// The conversation shared by the chat and the response detail screens.
    private(set) lazy var chatViewModel = makeChatViewModel()

    func makeRootViewModel() -> RootViewModel {
        RootViewModel(router: router, availability: AIAvailabilityCheck())
    }

    func makeChatViewModel() -> ChatViewModel {
        ChatViewModel(router: router, agentUseCase: agentUseCase, fileStore: ArtifactFileStore())
    }
}
