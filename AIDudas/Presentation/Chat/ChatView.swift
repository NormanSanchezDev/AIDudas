//
//  ChatView.swift
//  AIDudas
//
//  Created by Norman Sánchez on 12/12/26.
//

import PhotosUI
import SwiftUI

public struct ChatView: View {
    @Environment(\.aiTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme
    @FocusState private var isPromptFocused: Bool
    @State private var pickedPhoto: PhotosPickerItem?

    @State private var viewModel: ChatViewModel

    public init(viewModel: ChatViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    public var body: some View {
        WaveBackground {
            ScrollViewReader { proxy in
                ScrollView {
                    if viewModel.messages.isEmpty && !viewModel.isGenerating {
                        emptyStateView
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal, 24)
                            .padding(.top, 96)
                    } else {
                        messagesListView
                            .padding(.horizontal, 16)
                            .padding(.vertical, 16)
                    }
                }
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: viewModel.messages.count) { _, _ in
                    scrollToBottom(proxy: proxy)
                }
                .onChange(of: viewModel.isGenerating) { _, _ in
                    scrollToBottom(proxy: proxy)
                }
            }
        }
        .safeAreaBar(edge: .bottom) {
            composerBar
        }
    }

    private func scrollToBottom(proxy: ScrollViewProxy) {
        let targetId: AnyHashable? = if viewModel.isGenerating {
            "thinking-indicator"
        } else {
            viewModel.messages.last?.id
        }

        guard let targetId else { return }
        withAnimation(.easeOut(duration: 0.25)) {
            proxy.scrollTo(targetId, anchor: .bottom)
        }
    }

    @ViewBuilder
    private var messagesListView: some View {
        LazyVStack(spacing: 12) {
            ForEach(viewModel.messages) { message in
                messageBubble(for: message)
                    .id(message.id)
            }

            if viewModel.isGenerating {
                thinkingBubble
                    .id("thinking-indicator")
            }

            if let errorMessage = viewModel.errorMessage {
                errorBanner(message: errorMessage)
                    .id("error-banner")
            }
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func messageBubble(for message: ChatMessage) -> some View {
        switch message.role {
        case .user:
            HStack {
                Spacer(minLength: 48)
                VStack(alignment: .trailing, spacing: 6) {
                    if let data = message.imageData {
                        thumbnail(of: data, side: 140)
                    }

                    if !message.content.isEmpty {
                        Text(message.content)
                            .font(theme.typography.body)
                            .foregroundStyle(theme.colors.onPrimary)
                            .textSelection(.enabled)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background {
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .fill(theme.colors.primary)
                            }
                    }
                }
            }
        case .assistant:
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "sparkles")
                    .font(theme.typography.caption)
                    .foregroundStyle(theme.colors.primary)
                    .frame(width: 28, height: 28)
                    .background {
                        Circle()
                            .fill(theme.colors.surfaceSubtle)
                            .overlay {
                                Circle()
                                    .strokeBorder(theme.colors.border, lineWidth: 1)
                            }
                    }

                AssistantMessageView(
                    message: message,
                    onCreateImage: { url, artifact in
                        viewModel.attachImage(at: url, to: artifact.id, in: message.id)
                    },
                    onShowMore: {
                        viewModel.openDetail(of: message.id)
                    }
                )
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(theme.colors.surfaceSubtle)
                            .overlay {
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .strokeBorder(theme.colors.border, lineWidth: 1)
                            }
                    }

                Spacer(minLength: 32)
            }
        }
    }

    @ViewBuilder
    private var thinkingBubble: some View {
        HStack(alignment: .center, spacing: 8) {
            Image(systemName: "sparkles")
                .font(theme.typography.caption)
                .foregroundStyle(theme.colors.primary)
                .frame(width: 28, height: 28)
                .background {
                    Circle()
                        .fill(theme.colors.surfaceSubtle)
                        .overlay {
                            Circle()
                                .strokeBorder(theme.colors.border, lineWidth: 1)
                        }
                }

            HStack(spacing: 8) {
                ProgressView()
                    .controlSize(.small)
                    .tint(theme.colors.primary)
                Text(LocalizedStringKey("chat.status.thinking"))
                    .font(theme.typography.callout)
                    .foregroundStyle(theme.colors.textSecondary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(theme.colors.surfaceSubtle)
                    .overlay {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .strokeBorder(theme.colors.border, lineWidth: 1)
                    }
            }

            Spacer(minLength: 32)
        }
    }

    @ViewBuilder
    private func errorBanner(message: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(theme.typography.callout)
                .foregroundStyle(theme.colors.primary)

            Text(message)
                .font(theme.typography.footnote)
                .foregroundStyle(theme.colors.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button {
                viewModel.dismissError()
            } label: {
                Image(systemName: "xmark")
                    .font(theme.typography.caption)
                    .foregroundStyle(theme.colors.textSecondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(theme.colors.surfaceSubtle)
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(theme.colors.border, lineWidth: 1)
                }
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
        VStack(alignment: .leading, spacing: 8) {
            if let data = viewModel.attachedImageData {
                attachmentPreview(of: data)
            }

            HStack(alignment: .bottom, spacing: 10) {
                photoButton
                queryView
                sendButton
            }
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

    private var photoButton: some View {
        PhotosPicker(selection: $pickedPhoto, matching: .images) {
            Image(systemName: "photo.badge.plus")
                .font(theme.typography.callout)
                .foregroundStyle(theme.colors.primary)
                .frame(width: 32, height: 38)
        }
        .accessibilityLabel(LocalizedStringKey("chat.action.attachImage"))
        .onChange(of: pickedPhoto) { _, item in
            guard let item else { return }
            Task {
                viewModel.attachedImageData = try? await item.loadTransferable(type: Data.self)
                pickedPhoto = nil
            }
        }
    }

    private func attachmentPreview(of data: Data) -> some View {
        thumbnail(of: data, side: 64)
            .overlay(alignment: .topTrailing) {
                Button {
                    viewModel.attachedImageData = nil
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(theme.colors.onPrimary, theme.colors.primary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(LocalizedStringKey("chat.action.removeImage"))
            }
            .padding(.top, 6)
    }

    @ViewBuilder
    private func thumbnail(of data: Data, side: CGFloat) -> some View {
        if let image = ImageDownsampler.cgImage(from: data) {
            Image(decorative: image, scale: 1)
                .resizable()
                .scaledToFill()
                .frame(width: side, height: side)
                .clipShape(.rect(cornerRadius: 12))
        }
    }

    @ViewBuilder
    private var sendButton: some View {
        Button {
            isPromptFocused = false
            Task {
                await viewModel.sendMessage()
            }
        } label: {
            Image(systemName: "paperplane.fill")
                .font(theme.typography.callout.weight(.semibold))
                .foregroundStyle(viewModel.canSend ? theme.colors.onPrimary : theme.colors.primary)
                .frame(width: 38, height: 38)
                .glassEffect(
                    .regular
                        .tint(viewModel.canSend ? theme.colors.primary : theme.colors.primary.opacity(0.18))
                        .interactive(),
                    in: .circle
                )
        }
        .buttonStyle(.plain)
        .disabled(!viewModel.canSend)
        .accessibilityLabel(LocalizedStringKey("chat.action.send"))
        .animation(.easeInOut(duration: 0.18), value: viewModel.canSend)
    }

    @ViewBuilder
    public var queryView: some View {
        @Bindable var viewModel = viewModel

        TextField(
            "",
            text: $viewModel.prompt,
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
