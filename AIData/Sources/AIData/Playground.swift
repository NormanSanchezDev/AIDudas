//
//  Playground.swift
//  AIDudas
//
//  Created by Norman Sánchez on 13/12/26.
//

import AIDomain
import Playgrounds

#Playground {
    let orchestrator = GenerativeOrchestrator()
    print(AIAvailabilityCheck().unavailableReason() == nil)
    let request = AgentRequest(prompt: "Crea una vista de login en SwiftUI")
    _ = try await orchestrator.isValid(request)
    let response = try await orchestrator.generate(request)
    print(response.expert, response.artifacts.count, response.text)
}
