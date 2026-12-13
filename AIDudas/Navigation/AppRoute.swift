//
//  AppRoute.swift
//  AIDudas
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation

public enum ModelUnavailableReason: Hashable, Sendable {
    case appleIntelligenceNotEnabled
    case deviceNotEligible
    case modelNotReady
    case unknown
}

public enum AppRoute: Hashable, Sendable {
    case validation
    case chat
    case responseDetail(messageID: UUID)
    case error(ModelUnavailableReason)
}
