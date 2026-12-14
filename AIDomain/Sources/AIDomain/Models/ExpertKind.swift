/// The specialists the orchestrator can delegate a request to.
public nonisolated enum ExpertKind: String, CaseIterable, Hashable, Sendable {
    case marketing
    case design
    case business
    case technical
    case qa
    case imageAnalyzer
    case copywriter
}
