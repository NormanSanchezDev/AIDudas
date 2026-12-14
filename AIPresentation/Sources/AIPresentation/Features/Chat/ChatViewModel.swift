//
//  ChatViewModel.swift
//  AIDudas
//
//  Created by Norman Sánchez on 12/12/26.
//

import AIDomain
import Observation
import Foundation

public enum ChatRole: Equatable, Sendable {
    case user
    case assistant
}

public struct ChatMessage: Identifiable, Equatable, Sendable {
    public let id: UUID
    public let role: ChatRole
    public let content: String
    public let imageData: Data?
    public var response: AgentResponse?
    public let createdAt: Date

    public init(
        id: UUID = UUID(),
        role: ChatRole,
        content: String,
        imageData: Data? = nil,
        response: AgentResponse? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.role = role
        self.content = content
        self.imageData = imageData
        self.response = response
        self.createdAt = createdAt
    }
}

@MainActor
@Observable
public final class ChatViewModel {

    public var prompt: String = ""
    public var attachedImageData: Data?
    public private(set) var messages: [ChatMessage] = []
    public private(set) var isGenerating: Bool = false
    public private(set) var errorMessage: String?

    public var canSend: Bool {
        let hasText = !prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return (hasText || attachedImageData != nil) && !isGenerating
    }

    public let router: AppRouter
    private let agentUseCase: any AgentUseCase
    private let fileStore: any ArtifactStoring

    public init(
        router: AppRouter,
        agentUseCase: any AgentUseCase,
        fileStore: any ArtifactStoring
    ) {
        self.router = router
        self.agentUseCase = agentUseCase
        self.fileStore = fileStore
    }

    public func sendMessage() async {
        guard canSend else { return }
        let trimmedPrompt = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        let request = AgentRequest(prompt: trimmedPrompt, imageData: attachedImageData, history: history)

        errorMessage = nil
        prompt = ""
        attachedImageData = nil
        messages.append(ChatMessage(role: .user, content: trimmedPrompt, imageData: request.imageData))

        isGenerating = true
        defer { isGenerating = false }

        do {
            let response = savingDocuments(of: try await agentUseCase.generate(request))
            messages.append(ChatMessage(role: .assistant, content: response.text, response: response))
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Keeps the picture created for an image artifact.
    public func attachImage(at source: URL, to artifactID: UUID, in messageID: UUID) {
        guard let messageIndex = messages.firstIndex(where: { $0.id == messageID }),
              let artifactIndex = messages[messageIndex].response?.artifacts.firstIndex(where: { $0.id == artifactID })
        else { return }

        do {
            let url = try fileStore.saveImage(at: source, id: artifactID)
            messages[messageIndex].response?.artifacts[artifactIndex].fileURL = url
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    public func openDetail(of messageID: UUID) {
        router.push(.responseDetail(messageID: messageID))
    }

    public func dismissError() {
        errorMessage = nil
    }

    private var history: [ConversationTurn] {
        zip(messages, messages.dropFirst()).compactMap { question, answer in
            guard question.role == .user, answer.role == .assistant else { return nil }
            return ConversationTurn(prompt: question.content, answer: answer.content)
        }
    }

    private func savingDocuments(of response: AgentResponse) -> AgentResponse {
        var saved = response
        for index in saved.artifacts.indices where saved.artifacts[index].kind == .document {
            let artifact = saved.artifacts[index]
            saved.artifacts[index].fileURL = try? fileStore.saveDocument(
                artifact.content,
                title: artifact.title,
                id: artifact.id
            )
        }
        return saved
    }
}
