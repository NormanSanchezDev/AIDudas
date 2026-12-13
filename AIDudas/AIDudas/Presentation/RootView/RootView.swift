//
//  RootView.swift
//  AIDudas
//
//  Created by Norman Sánchez on 13/12/26.
//

import SwiftUI

public struct RootView: View {
    @Environment(\.aiTheme) private var theme
    @Environment(\.scenePhase) private var scenePhase

    @State private var viewModel: RootViewModel

    let dependencies: AppDependencies

    public init(
        dependencies: AppDependencies,
        viewModel: RootViewModel
    ) {
        self.dependencies = dependencies
        _viewModel = State(initialValue: viewModel)
    }

    public var body: some View {
        @Bindable var router = viewModel.router

        NavigationStack(path: $router.path) {
            routeView(for: router.root)
                .navigationDestination(for: AppRoute.self) { route in
                    routeView(for: route)
                }
        }
        .environment(router)
        .task {
            viewModel.validateModelAvailability()
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                viewModel.validateModelAvailability()
            }
        }
        .animation(.easeInOut(duration: 0.25), value: router.root)
    }

    @ViewBuilder
    private func routeView(for route: AppRoute) -> some View {
        switch route {
        case .validation:
            validationView
        case .chat:
            ChatView(viewModel: dependencies.chatViewModel)
        case .responseDetail(let messageID):
            ResponseDetailView(viewModel: dependencies.chatViewModel, messageID: messageID)
        case .error(let reason):
            errorView(for: reason)
        }
    }

    @ViewBuilder
    private var validationView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .controlSize(.large)
                .tint(theme.colors.primary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            theme.colors.background
                .ignoresSafeArea()
        }
    }

    @ViewBuilder
    private func errorView(for reason: ModelUnavailableReason) -> some View {
        ErrorView {
            VStack(spacing: 16) {
                Text(errorMessageKey(for: reason))
                    .font(theme.typography.body)
                    .foregroundStyle(theme.colors.textSecondary)
                    .multilineTextAlignment(.center)

                Button {
                    viewModel.validateModelAvailability()
                } label: {
                    Text(LocalizedStringKey("common.action.retry"))
                        .font(theme.typography.headline)
                        .foregroundStyle(theme.colors.onPrimary)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(theme.colors.primary, in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func errorMessageKey(for reason: ModelUnavailableReason) -> LocalizedStringKey {
        switch reason {
        case .appleIntelligenceNotEnabled:
            LocalizedStringKey("error.model.notEnabled")
        case .deviceNotEligible:
            LocalizedStringKey("error.model.deviceNotEligible")
        case .modelNotReady:
            LocalizedStringKey("error.model.notReady")
        case .unknown:
            LocalizedStringKey("error.model.unknown")
        }
    }
}

#if DEBUG
#Preview {
    let router = AppRouter()
    RootView(
        dependencies: AppDependencies(router: router),
        viewModel: RootViewModel(router: router)
    )
    .aiTheme()
}
#endif
