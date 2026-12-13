import FoundationModels

@MainActor
public protocol ResponseValidating {
    func validate(
        _ request: AgentRequest,
        brainstorm: Brainstorm?,
        response: AgentResponse
    ) async throws -> Validation?
}

/// Structured verdict the validator model fills in.
@Generable
nonisolated struct ValidationVerdict {
    @Guide(description: "What the answer lacks or gets wrong. Empty when it fulfills the request")
    let missing: String
    @Guide(description: "True when the answer delivers what the user asked, even if it could be better")
    let isComplete: Bool
}

/// The last stage: an expert reviewer checks that the answer really fulfills the request.
@MainActor
public final class ResponseValidator: ResponseValidating {
    private static let promptCharacterLimit = 800
    private static let answerCharacterLimit = 1500
    private static let artifactCharacterLimit = 1200

    private let model: SystemLanguageModel

    public init(model: SystemLanguageModel = .default) {
        self.model = model
    }

    /// Returns the verdict, or `nil` when the answer could not be reviewed.
    ///
    /// A failed review never discards an answer that is already written.
    public func validate(
        _ request: AgentRequest,
        brainstorm: Brainstorm?,
        response: AgentResponse
    ) async throws -> Validation? {
        let session = LanguageModelSession(
            model: model,
            instructions: """
            You are a demanding but fair \(response.expert.rawValue) reviewer.
            Check that the answer delivers what the request asks. Do not rewrite it.
            A listed file, document or picture counts as delivered.
            Text cut with … is shortened for you and is not a defect.
            \(ResponseLanguage.instruction(for: request.prompt))
            """
        )
        do {
            let verdict = try await session.respond(
                to: reviewPrompt(request: request, brainstorm: brainstorm, response: response),
                generating: ValidationVerdict.self,
                options: GenerationOptions(samplingMode: .greedy, maximumResponseTokens: 150)
            ).content
            return Validation(isComplete: verdict.isComplete, feedback: verdict.missing)
        } catch is CancellationError {
            throw CancellationError()
        } catch {
            return nil
        }
    }

    private func reviewPrompt(request: AgentRequest, brainstorm: Brainstorm?, response: AgentResponse) -> String {
        let artifacts = response.artifacts
            .map { artifact in
                "\(label(for: artifact.kind)) \(artifact.title): "
                    + shortened(artifact.content, to: Self.artifactCharacterLimit / max(response.artifacts.count, 1))
            }
            .joined(separator: "\n")
        return """
        Request: \(shortened(request.prompt, to: Self.promptCharacterLimit))
        Goal: \(brainstorm?.goal ?? "")
        Answer:
        \(shortened(response.text, to: Self.answerCharacterLimit))
        \(artifacts)
        """
    }

    private func label(for kind: AgentArtifact.Kind) -> String {
        switch kind {
        case .code: "Code file"
        case .image: "Picture"
        case .document: "Document"
        }
    }

    private func shortened(_ text: String, to limit: Int) -> String {
        text.count > limit ? "\(text.prefix(limit))…" : text
    }
}
