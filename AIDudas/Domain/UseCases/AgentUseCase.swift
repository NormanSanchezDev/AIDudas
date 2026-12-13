//
//  AgentUseCase.swift
//  AIDudas
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation

public protocol AgentUseCase {
    func generate(prompt: String) async throws -> String
}
