@MainActor
public protocol GenerativeOrchestrating {
    func generate(_ request: AgentRequest) async throws -> AgentResponse
    func isValid(_ request: AgentRequest) async throws -> Bool
}
