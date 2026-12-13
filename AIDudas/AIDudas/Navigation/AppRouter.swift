//
//  AppRouter.swift
//  AIDudas
//
//  Created by Norman Sánchez on 13/12/26.
//

import Observation

@MainActor
@Observable
public final class AppRouter {
    public private(set) var root: AppRoute
    public var path: [AppRoute] = []
    
    public init(root: AppRoute = .validation) {
        self.root = root
    }
    
    /// Replaces the current flow and clears its stack.
    public func setRoot(_ route: AppRoute) {
        path.removeAll()
        root = route
    }
    
    public var current: AppRoute { path.last ?? root }

    public func push(_ route: AppRoute) {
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
