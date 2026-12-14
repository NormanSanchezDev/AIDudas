//
//  AppRoute.swift
//  AIDudas
//
//  Created by Norman Sánchez on 13/12/26.
//

import AIDomain
import Foundation

public enum AppRoute: Hashable, Sendable {
    case validation
    case chat
    case responseDetail(messageID: UUID)
    case error(ModelUnavailableReason)
}
