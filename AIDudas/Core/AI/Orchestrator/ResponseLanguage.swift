import Foundation
import NaturalLanguage

/// Picks the language a response must be written in.
///
/// Small on-device models drift to other languages unless the language is named.
public nonisolated enum ResponseLanguage {
    private static let supported: [NLLanguage] = [.spanish, .english, .portuguese, .french, .german, .italian]
    private static let minimumConfidence = 0.6

    /// Language code of `prompt`, or of `preferred` when the text is too short to tell.
    public static func code(
        for prompt: String,
        preferred: String = Locale.preferredLanguages.first ?? "en"
    ) -> String {
        let preferredCode = String(preferred.prefix(2))
        let recognizer = NLLanguageRecognizer()
        recognizer.languageConstraints = supported
        recognizer.processString(prompt)

        guard let guess = recognizer.languageHypotheses(withMaximum: 1).first,
              guess.value >= minimumConfidence else {
            return preferredCode
        }
        return guess.key.rawValue
    }

    /// The instruction that names the language for the model.
    public static func instruction(for prompt: String) -> String {
        let code = code(for: prompt)
        let name = Locale(identifier: "en_US").localizedString(forLanguageCode: code) ?? "English"
        return "You MUST respond in \(name)."
    }
}
