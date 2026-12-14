//
//  AIDudasApp.swift
//  AIDudas
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI
import AIPresentation
import AIDesign

@main
struct AIDudasApp: App {
    private let dependencies: AppDependencies
    @State private var rootViewModel: RootViewModel

    init() {
        let router = AppRouter()
        let dependencies = AppDependencies(router: router)
        self.dependencies = dependencies
        _rootViewModel = State(initialValue: dependencies.makeRootViewModel())
    }

    var body: some Scene {
        WindowGroup {
            RootView(chatViewModel: dependencies.chatViewModel, viewModel: rootViewModel)
                .aiTheme()
        }
    }
}

#if DEBUG
#Preview("Root") {
    let dependencies = AppDependencies(router: AppRouter())
    RootView(chatViewModel: dependencies.chatViewModel, viewModel: dependencies.makeRootViewModel())
        .aiTheme()
}
#Preview("Light") {
    ChatView(viewModel: AppDependencies(router: AppRouter()).makeChatViewModel())
        .aiTheme()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    ChatView(viewModel: AppDependencies(router: AppRouter()).makeChatViewModel())
        .aiTheme()
        .preferredColorScheme(.dark)
}
#endif
