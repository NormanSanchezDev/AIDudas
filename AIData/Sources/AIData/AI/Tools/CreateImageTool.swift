import AIDomain
import FoundationModels

/// Lets an expert request a picture.
///
/// The picture itself is rendered by Image Playground when the user asks for it,
/// because iOS 27 deprecates creating images without its system interface.
public nonisolated struct CreateImageTool: Tool {
    @Generable
    public nonisolated struct Arguments {
        @Guide(description: "Short name of the picture")
        public let title: String
        @Guide(description: "Visual description of the picture, in one or two sentences")
        public let concept: String
    }

    public let name = "createImage"
    public let description = "Prepares a picture for the user from a visual description."
    private let collector: ArtifactCollector

    public init(collector: ArtifactCollector) {
        self.collector = collector
    }

    public func call(arguments: Arguments) async throws -> String {
        await collector.add(
            AgentArtifact(kind: .image, title: arguments.title, content: arguments.concept)
        )
    }
}
