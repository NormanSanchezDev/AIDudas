import AIDomain
import Foundation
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
    @Guide(description: "Something explicitly requested that is missing or wrong. Empty when nothing is")
    let missing: String
    @Guide(description: "Words copied from the request that name what is missing. Empty when nothing is")
    let requestedWords: String
    @Guide(description: "True when everything explicitly requested is there, even if it could be better")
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
        guard !response.text.isEmpty || !response.artifacts.isEmpty else {
            return Validation(isComplete: false, feedback: "The answer is empty")
        }

        let session = LanguageModelSession(
            model: model,
            instructions: """
            You are a demanding but fair \(response.expert.rawValue) reviewer.
            Check that the answer delivers what the request asks. Do not rewrite it.
            It is complete unless something the request explicitly asks for is missing or wrong.
            Never require extras the request did not mention.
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
            let isRejected = !verdict.isComplete
                && Self.isGrounded(verdict.requestedWords, in: request.prompt, missingFrom: delivered(response))
            return Validation(isComplete: !isRejected, feedback: isRejected ? verdict.missing : "")
        } catch is CancellationError {
            throw CancellationError()
        } catch {
            return nil
        }
    }

    /// Whether a complaint points to something the user really asked for.
    ///
    /// Small models invent requirements, so the quoted words must be part of the request
    /// and absent from what was delivered. Quoting almost the whole request is not a
    /// specific complaint either.
    public nonisolated static func isGrounded(_ quote: String, in request: String, missingFrom answer: String) -> Bool {
        let words = quote.trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters))
        guard words.count >= 4, words.count * 5 < request.count * 4 else { return false }
        let options: String.CompareOptions = [.caseInsensitive, .diacriticInsensitive]
        return request.range(of: words, options: options) != nil && answer.range(of: words, options: options) == nil
    }

    private func delivered(_ response: AgentResponse) -> String {
        ([response.text] + response.artifacts.flatMap { [$0.title, $0.content] }).joined(separator: "\n")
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
