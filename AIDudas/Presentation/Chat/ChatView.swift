//
//  ChatView.swift
//  AIDudas
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

public struct ChatView: View {
    @Environment(\.aiTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme
    @FocusState private var isPromptFocused: Bool

    @State var viewModel: ChatViewModel
    
    public init(viewModel: ChatViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    private var canSend: Bool {
        !viewModel.uiState.prompt.wrappedValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    public var body: some View {
        WaveBackground {
            ScrollView {
                emptyStateView
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 24)
                    .padding(.top, 96)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .safeAreaBar(edge: .bottom) {
            composerBar
        }
    }

    @ViewBuilder
    private var emptyStateView: some View {
        VStack(spacing: 12) {
            Image(systemName: "sparkles")
                .font(theme.typography.title2)
                .foregroundStyle(theme.colors.primary)
                .frame(width: 52, height: 52)
                .background {
                    Circle()
                        .fill(theme.colors.surfaceSubtle)
                        .overlay {
                            Circle()
                                .strokeBorder(theme.colors.border, lineWidth: 1)
                        }
                }

            Text(LocalizedStringKey("chat.empty.title"))
                .font(theme.typography.title2)
                .foregroundStyle(theme.colors.textPrimary)

            Text(LocalizedStringKey("chat.empty.subtitle"))
                .font(theme.typography.callout)
                .foregroundStyle(theme.colors.textSecondary)
                .multilineTextAlignment(.center)
        }
    }

    @ViewBuilder
    private var composerBar: some View {
        HStack(alignment: .bottom, spacing: 10) {
            queryView
            sendButton
        }
        .padding(.leading, 16)
        .padding(.trailing, 8)
        .padding(.vertical, 8)
        .background {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(theme.colors.surfaceSubtle)
                .overlay {
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .strokeBorder(theme.colors.border, lineWidth: 1)
                }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 10)
        .frame(maxWidth: .infinity)
        .background {
            LinearGradient(
                colors: [
                    theme.colors.background.opacity(0),
                    theme.colors.background.opacity(colorScheme == .dark ? 0.55 : 0.65)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea(edges: .bottom)
        }
    }

    @ViewBuilder
    private var sendButton: some View {
        Button {
            isPromptFocused = false

            Task {
                try await viewModel.generate()
            }
            
        } label: {
            Image(systemName: "paperplane.fill")
                .font(theme.typography.callout.weight(.semibold))
                .foregroundStyle(canSend ? theme.colors.onPrimary : theme.colors.primary)
                .frame(width: 38, height: 38)
                .glassEffect(
                    .regular
                        .tint(canSend ? theme.colors.primary : theme.colors.primary.opacity(0.18))
                        .interactive(),
                    in: .circle
                )
        }
        .buttonStyle(.plain)
        .disabled(!canSend)
        .accessibilityLabel(LocalizedStringKey("chat.action.send"))
        .animation(.easeInOut(duration: 0.18), value: canSend)
    }

    @ViewBuilder
    public var queryView: some View {
        TextField(
            "",
            text: viewModel.uiState.prompt,
            prompt: Text(LocalizedStringKey("chat.placeholder.prompt"))
                .font(theme.typography.body)
                .foregroundStyle(theme.colors.textSecondary),
            axis: .vertical
        )
        .font(theme.typography.body)
        .foregroundStyle(theme.colors.textPrimary)
        .tint(theme.colors.primary)
        .autocorrectionDisabled(true)
        .lineLimit(1...5)
        .multilineTextAlignment(.leading)
        .focused($isPromptFocused)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#if DEBUG
#Preview("Light") {
    ChatView(viewModel: ChatViewModel(router: AppRouter(), agentUseCase: AgentUseCaseImpl(generativeOrchestrator: GenerativeOrchestrator())))
        .aiTheme()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    ChatView(viewModel: ChatViewModel(router: AppRouter(), agentUseCase: AgentUseCaseImpl(generativeOrchestrator: GenerativeOrchestrator())))
        .aiTheme()
        .preferredColorScheme(.dark)
}
#endif
