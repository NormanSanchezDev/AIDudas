/// Splits the model context between instructions, prompt and response.
public nonisolated struct TokenBudget: Hashable, Sendable {
    public let contextSize: Int

    public init(contextSize: Int) {
        self.contextSize = contextSize
    }

    /// Smallest room left for a response before a request is rejected.
    public var minimumResponseTokens: Int {
        min(768, contextSize / 4)
    }

    /// Tokens available to the response, or `nil` when the request does not fit.
    ///
    /// - Parameters:
    ///   - fixed: Tokens spent on instructions and tool schemas.
    ///   - prompt: Tokens spent on the prompt, history included.
    public func responseTokens(fixed: Int, prompt: Int) -> Int? {
        let available = contextSize - fixed - prompt
        return available >= minimumResponseTokens ? available : nil
    }
}
