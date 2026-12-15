//
//  MainView.swift
//  AIPresentation
//
//  Created by Norman Sánchez on 15/12/26.
//

import SwiftUI
import AIDesign

public struct MainView: View {
    @Environment(\.aiTheme) private var theme
    @Environment(\.scenePhase) private var scenePhase
    
 
    let mainRouter: MainRouter = MainRouter()
    @State var viewModel: MainViewModel
    
    public init(viewModel: MainViewModel) {
        _viewModel = State(initialValue: viewModel)

    }
    
    public var body: some View {
        @Bindable var mainRouter = viewModel.mainRouter
        
        NavigationStack(path: $mainRouter.path) {
            routeView(for: mainRouter.root)
                .navigationDestination(for: MainRoute.self) { route in
                    routeView(for: route)
                }
                .environment(mainRouter)
        }
    }
    
    @ViewBuilder
    private func routeView(for route: MainRoute) -> some View {
        switch route {
        case .home:
            HomeView(viewModel: HomeViewModel(mainRouter: mainRouter))
        case .chat:
            EmptyView()
        case .more:
            EmptyView()
        case .usecases:
            EmptyView()
        }
    }
    
}
