public enum ModelUnavailableReason: Hashable, Sendable {
    case appleIntelligenceNotEnabled
    case deviceNotEligible
    case modelNotReady
    case unknown
}

@MainActor
public protocol ModelAvailabilityChecking {
    func unavailableReason() -> ModelUnavailableReason?
}
