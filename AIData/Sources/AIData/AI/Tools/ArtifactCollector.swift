import AIDomain
import FoundationModels

/// Gathers the artifacts created by tools during one response.
public actor ArtifactCollector {
    private let limit: Int
    public private(set) var artifacts: [AgentArtifact] = []

    public init(limit: Int = 4) {
        self.limit = limit
    }

    /// Stores an artifact and returns the short reply the model receives.
    ///
    /// The reply never echoes the content, so it does not spend context twice.
    public func add(_ artifact: AgentArtifact) -> String {
        guard artifacts.count < limit else {
            return "Artifact limit reached. Answer now."
        }
        artifacts.append(artifact)
        return "Saved. The user already sees it. Do not repeat it; summarize it briefly."
    }
}

extension ExpertToolKind {
    /// Builds the tool of this kind, writing its results into `collector`.
    public nonisolated func makeTool(collector: ArtifactCollector) -> any Tool {
        switch self {
        case .code: CreateCodeTool(collector: collector)
        case .image: CreateImageTool(collector: collector)
        case .document: CreateDocumentTool(collector: collector)
        }
    }
}
