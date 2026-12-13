import CoreGraphics
import Foundation
import FoundationModels
import ImageIO
import Testing
import UniformTypeIdentifiers
@testable import AIDudas

@MainActor
struct VisionProbe {
    @Test func probe() async {
        var history: [ConversationTurn] = []
        for prompt in [
            "Crea una vista de login en SwiftUI",
            "Crea un icono de un cohete azul",
            "Escribe un documento con un plan de lanzamiento para mi app"
        ] {
            let start = Date()
            do {
                let response = try await GenerativeOrchestrator().generate(
                    AgentRequest(prompt: prompt, history: history)
                )
                history.append(ConversationTurn(prompt: prompt, answer: response.text))
                print("PROBE|\(Int(Date().timeIntervalSince(start)))s|\(response.expert)|\(response.artifacts.count)|\(response.usage?.input ?? 0)/\(response.usage?.output ?? 0)")
            } catch {
                print("PROBE|\(Int(Date().timeIntervalSince(start)))s|ERROR|\(error)")
            }
        }
    }
}
