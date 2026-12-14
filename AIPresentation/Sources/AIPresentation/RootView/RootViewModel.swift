//
//  RootViewModel.swift
//  AIDudas
//
//  Created by Norman Sánchez on 13/12/26.
//

import AIDomain
import Foundation
import Observation

@Observable
@MainActor
public final class RootViewModel {
    private let availability: any ModelAvailabilityChecking
    public let router: AppRouter

    public init(
        router: AppRouter,
        availability: any ModelAvailabilityChecking
    ) {
        self.router = router
        self.availability = availability
    }

    public func validateModelAvailability() {
        let targetRoute = availability.unavailableReason().map(AppRoute.error) ?? .chat

        guard router.root != targetRoute else { return }
        router.setRoot(targetRoute)
    }

    public func push(_ route: AppRoute) {
        router.push(route)
    }
}
