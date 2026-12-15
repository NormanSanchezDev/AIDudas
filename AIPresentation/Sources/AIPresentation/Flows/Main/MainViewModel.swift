//
//  MainViewModel.swift
//  AIPresentation
//
//  Created by Norman Sánchez on 15/12/26.
//

import AIDomain
import Foundation
import Observation

@MainActor
@Observable
public final class MainViewModel {
    public let mainRouter: MainRouter
    
    public init(
        mainRouter: MainRouter
    ) {
        self.mainRouter = mainRouter
    }
    

    public func push(_ route: MainRoute) {
        mainRouter.push(route)
    }
}
