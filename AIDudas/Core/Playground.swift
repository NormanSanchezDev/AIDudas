//
//  Playground.swift
//  AIDudas
//
//  Created by Norman Sánchez on 13/12/26.
//

import Playgrounds

#Playground {
    let orchestrator = GenerativeOrchestrator()
    print(AIAvailabilityCheck().isModelAvailable())
    let prompt = """
        Cuentame como te sientes hoy
        """
    try await orchestrator.isValid(prompt: prompt)
    let response = try await orchestrator.generate(prompt: prompt)

}
