//
//  RootViewModel.swift
//  AIDudas
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation
import Observation
import FoundationModels

@Observable
@MainActor
public final class RootViewModel {
    private let modelIntelligence: SystemLanguageModel
    public let router: AppRouter

    public init(
        router: AppRouter,
        modelIntelligence: SystemLanguageModel = .default
    ) {
        self.router = router
        self.modelIntelligence = modelIntelligence
    }

    public func validateModelAvailability() {
        let targetRoute: AppRoute = switch modelIntelligence.availability {
        case .available:
            .chat
        case .unavailable(.appleIntelligenceNotEnabled):
            .error(.appleIntelligenceNotEnabled)
        case .unavailable(.deviceNotEligible):
            .error(.deviceNotEligible)
        case .unavailable(.modelNotReady):
            .error(.modelNotReady)
        case .unavailable:
            .error(.unknown)
        }

        guard router.root != targetRoute else { return }
        router.setRoot(targetRoute)
    }

    public func push(_ route: AppRoute) {
        router.push(route)
    }
}
