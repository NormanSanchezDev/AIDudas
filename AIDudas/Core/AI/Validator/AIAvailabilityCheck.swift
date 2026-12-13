//
//  Validator.swift
//  AIDudas
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation
import FoundationModels

@MainActor
public final class AIAvailabilityCheck {
    private let modelIntelligence: SystemLanguageModel = .default
    
    public init() { }
    
    public func isModelAvailable() -> Bool {
        return switch modelIntelligence.availability {
        case .available:
            true
        case .unavailable:
            false
        }
    }
}
