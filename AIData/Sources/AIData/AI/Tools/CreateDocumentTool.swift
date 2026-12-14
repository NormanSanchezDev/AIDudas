import AIDomain
import FoundationModels

/// Lets an expert write a Markdown document.
public nonisolated struct CreateDocumentTool: Tool {
    @Generable
    public nonisolated struct Arguments {
        @Guide(description: "Document title")
        public let title: String
        @Guide(description: "Complete document body in Markdown")
        public let markdown: String
    }

    public let name = "createDocument"
    public let description = "Creates a Markdown document the user can read and share."
    private let collector: ArtifactCollector

    public init(collector: ArtifactCollector) {
        self.collector = collector
    }

    public func call(arguments: Arguments) async throws -> String {
        await collector.add(
            AgentArtifact(kind: .document, title: arguments.title, content: arguments.markdown)
        )
    }
}
