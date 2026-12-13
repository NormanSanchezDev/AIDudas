//
//  AIDudasApp.swift
//  AIDudas
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI
import SwiftData

@main
struct AIDudasApp: App {
    private let dependencies: AppDependencies
    @State private var router: AppRouter
    @State private var rootViewModel: RootViewModel

    init() {
        let router = AppRouter()
        let dependencies = AppDependencies(router: router)
        self.dependencies = dependencies
        _router = State(initialValue: router)
        _rootViewModel = State(initialValue: dependencies.makeRootViewModel())
    }

    var body: some Scene {
        WindowGroup {
            RootView(dependencies: dependencies, viewModel: rootViewModel)
                .aiTheme()
        }
    }
}
