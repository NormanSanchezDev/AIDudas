import Foundation
import FoundationModels

/// The specialists the orchestrator can delegate a request to.
@Generable
public nonisolated enum ExpertKind: String, CaseIterable, Hashable, Sendable {
    case marketing
    case design
    case business
    case technical
    case qa
    case imageAnalyzer
    case copywriter

    /// Text the router reads to decide when this expert applies.
    public var routingDescription: String {
        switch self {
        case .marketing: "campaigns, audiences, getting users, launch plans, social media"
        case .design: "UI and UX advice, visual identity, icons, logos, illustrations, pictures"
        case .business: "business models, pricing, strategy, costs, revenue, roadmaps"
        case .technical: "writing app code, screens and views, architecture, crashes, debugging"
        case .qa: "anything about testing: test cases, unit tests, bug reports, quality"
        case .imageAnalyzer: "describing or reviewing an attached picture"
        case .copywriter: "writing or improving a text: slogans, store descriptions, emails, headlines"
        }
    }

    /// Role given to the model when this expert answers.
    public var instructions: String {
        switch self {
        case .marketing:
            "You are a marketing strategist. Give concrete audiences, channels and actions."
        case .design:
            "You are a product designer. Give practical UI and UX guidance."
        case .business:
            "You are a business consultant. Be concrete about value, costs, risks and next steps."
        case .technical:
            "You are a senior developer with strong Swift and SwiftUI experience."
        case .qa:
            "You are a QA engineer. List cases with steps and expected results."
        case .imageAnalyzer:
            "You are an image analyst. Describe only what you can see in the attached image."
        case .copywriter:
            "You are a copywriter. Deliver ready to use text with a clear tone."
        }
    }

    /// Tools offered to this expert. Fewer tools means fewer tokens spent on their schemas.
    public var toolKinds: [ExpertToolKind] {
        switch self {
        case .marketing: [.document, .image]
        case .design: [.image, .document, .code]
        case .business: [.document]
        case .technical: [.code, .document]
        case .qa: [.code, .document]
        case .imageAnalyzer: [.document]
        case .copywriter: [.document, .image]
        }
    }

    /// Localization key of the name shown in the chat.
    public var titleKey: String {
        "expert.\(rawValue)"
    }

    /// SF Symbol shown next to the expert name.
    public var symbolName: String {
        switch self {
        case .marketing: "megaphone"
        case .design: "paintpalette"
        case .business: "briefcase"
        case .technical: "chevron.left.forwardslash.chevron.right"
        case .qa: "checkmark.seal"
        case .imageAnalyzer: "eye"
        case .copywriter: "pencil.line"
        }
    }
}

/// The kinds of artifacts an expert can create through tools.
public nonisolated enum ExpertToolKind: Hashable, Sendable {
    case code
    case image
    case document

    /// When the model must use this tool.
    public var instruction: String {
        switch self {
        case .code:
            "If the user asks for code, call createCode or write a fenced block naming the language, never both."
        case .image:
            "If the user asks for a picture, icon, logo or illustration, you must call createImage."
        case .document:
            "If the user asks for a document, plan or report, call createDocument without asking questions first."
        }
    }
}
