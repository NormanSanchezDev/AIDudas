//
//  Validator.swift
//  AIDudas
//
//  Created by Norman Sánchez on 13/12/26.
//

import AIDomain
import FoundationModels

@MainActor
public struct AIAvailabilityCheck: ModelAvailabilityChecking {
    private let model: SystemLanguageModel

    public init(model: SystemLanguageModel = .default) {
        self.model = model
    }

    public func unavailableReason() -> ModelUnavailableReason? {
        switch model.availability {
        case .available: nil
        case .unavailable(.appleIntelligenceNotEnabled): .appleIntelligenceNotEnabled
        case .unavailable(.deviceNotEligible): .deviceNotEligible
        case .unavailable(.modelNotReady): .modelNotReady
        case .unavailable: .unknown
        }
    }
}
