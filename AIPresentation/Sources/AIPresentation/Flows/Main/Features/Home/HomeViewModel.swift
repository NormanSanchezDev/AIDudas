//
//  HomeViewModel.swift
//  AIPresentation
//
//  Created by Norman Sánchez on 15/12/26.
//

import Foundation
import Observation

@MainActor
@Observable
public final class HomeViewModel {
    public private(set) var uiState: HomeUI = .init()
    
    private let mainRouter: MainRouter
    
    public init(mainRouter: MainRouter) {
        self.mainRouter = mainRouter
    }
}
