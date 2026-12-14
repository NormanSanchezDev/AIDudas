import AICore
import AIDomain

extension [AgentArtifact] {
    /// Drops code artifacts that the explanation already shows in a fenced block.
    ///
    /// Small models often write the code and also send it through a tool.
    nonisolated func removingCode(shownIn markdown: String) -> [AgentArtifact] {
        let shown = MarkdownParser.blocks(from: markdown).compactMap { block in
            if case .code(_, let code) = block {
                code.filter { !$0.isWhitespace }
            } else {
                nil
            }
        }
        return filter { artifact in
            guard case .code = artifact.kind else { return true }
            let content = artifact.content.filter { !$0.isWhitespace }
            return !shown.contains { $0.contains(content) }
        }
    }
}
