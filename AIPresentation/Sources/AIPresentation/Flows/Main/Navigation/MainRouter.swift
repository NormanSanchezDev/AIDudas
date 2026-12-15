//
//  MainRouter.swift
//  AIPresentation
//
//  Created by Norman Sánchez on 15/12/26.
//

import Foundation

@MainActor
@Observable
public final class MainRouter {
    public private(set) var root: MainRoute
    public var path: [MainRoute] = []
    
    public init(root: MainRoute = .home) {
        self.root = root
    }
    
    /// Replaces the current flow and clears its stack.
    public func setRoot(_ route: MainRoute) {
        path.removeAll()
        root = route
    }
    
    public var current: MainRoute { path.last ?? root }

    public func push(_ route: MainRoute) {
        guard current != route else { return }
        path.append(route)
    }
    
    public func pop() {
        _ = path.popLast()
    }
    
    public func popToRoot() {
        path.removeAll()
    }
}
