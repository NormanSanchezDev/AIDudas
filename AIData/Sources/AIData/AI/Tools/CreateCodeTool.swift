import AIDomain
import FoundationModels

/// Lets an expert hand over source code as a separate artifact.
public nonisolated struct CreateCodeTool: Tool {
    @Generable
    public nonisolated struct Arguments {
        @Guide(description: "Short file name, for example ContentView.swift")
        public let title: String
        @Guide(description: "Programming language, for example swift, kotlin or python")
        public let language: String
        @Guide(description: "The complete code, without Markdown fences")
        public let code: String
    }

    public let name = "createCode"
    public let description = "Creates a code file the user can read and copy."
    private let collector: ArtifactCollector

    public init(collector: ArtifactCollector) {
        self.collector = collector
    }

    public func call(arguments: Arguments) async throws -> String {
        await collector.add(
            AgentArtifact(
                kind: .code(language: arguments.language.lowercased()),
                title: arguments.title,
                content: arguments.code
            )
        )
    }
}
