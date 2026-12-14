//
//  AIDudasTests.swift
//  AIDudasTests
//
//  Created by Norman Sánchez on 12/12/26.
//

import AICore
import AIDomain
import AIPresentation
import Foundation
import Testing
@testable import AIData
@testable import AIDudas

@MainActor
private final class MockOrchestrator: GenerativeOrchestrating {
    var validResult = true
    var generateResult = "Mock AI response"
    private(set) var receivedRequests: [AgentRequest] = []

    func generate(_ request: AgentRequest) async throws -> AgentResponse {
        receivedRequests.append(request)
        return AgentResponse(text: generateResult, expert: .technical)
    }

    func isValid(_ request: AgentRequest) async throws -> Bool {
        validResult
    }
}

@MainActor
private final class MockRouter: ExpertRouting {
    var result = RoutingResult(expert: .marketing, reason: "Campaign question")

    func route(_ request: AgentRequest) async throws -> RoutingResult {
        result
    }
}

@MainActor
private final class MockRunner: ExpertRunning {
    private(set) var receivedExperts: [ExpertKind] = []

    private(set) var receivedFeedback: [String?] = []
    var stages: StageLog?

    func run(
        _ request: AgentRequest,
        routing: RoutingResult,
        brainstorm: Brainstorm?,
        feedback: String?
    ) async throws -> AgentResponse {
        stages?.names.append("specialist")
        receivedExperts.append(routing.expert)
        receivedFeedback.append(feedback)
        return AgentResponse(text: "Done", expert: routing.expert, routingReason: routing.reason)
    }
}

@MainActor
private final class StageLog {
    var names: [String] = []
}

@MainActor
private final class MockFacilitator: Brainstorming {
    var stages: StageLog?

    func brainstorm(_ request: AgentRequest, routing: RoutingResult) async throws -> Brainstorm? {
        stages?.names.append("brainstorm")
        return Brainstorm(goal: "Launch the app", ideas: ["Audience"])
    }
}

@MainActor
private final class MockValidator: ResponseValidating {
    var verdict = Validation(isComplete: true)
    var stages: StageLog?

    func validate(
        _ request: AgentRequest,
        brainstorm: Brainstorm?,
        response: AgentResponse
    ) async throws -> Validation? {
        stages?.names.append("validator")
        return verdict
    }
}

@MainActor
private final class MockAgentUseCase: AgentUseCase {
    var response = AgentResponse(text: "Respuesta de prueba", expert: .technical)
    var errorToThrow: Error?
    private(set) var receivedRequests: [AgentRequest] = []

    func generate(_ request: AgentRequest) async throws -> AgentResponse {
        receivedRequests.append(request)
        if let errorToThrow {
            throw errorToThrow
        }
        return response
    }
}

@MainActor
struct AgentUseCaseTests {

    @Test func callsOrchestratorWithTrimmedPrompt() async throws {
        let orchestrator = MockOrchestrator()
        let useCase = AgentUseCaseImpl(orchestrator: orchestrator)

        let result = try await useCase.generate(AgentRequest(prompt: "  ¿Cómo funciona SwiftUI?  "))

        #expect(result.text == "Mock AI response")
        #expect(orchestrator.receivedRequests.map(\.prompt) == ["¿Cómo funciona SwiftUI?"])
    }

    @Test(arguments: [("   \n ", AgentUseCaseError.emptyPrompt), ("¿?!!", .unintelligiblePrompt)])
    func rejectsPromptWithoutContent(prompt: String, error: AgentUseCaseError) async {
        let orchestrator = MockOrchestrator()
        let useCase = AgentUseCaseImpl(orchestrator: orchestrator)

        await #expect(throws: error) {
            _ = try await useCase.generate(AgentRequest(prompt: prompt))
        }
        #expect(orchestrator.receivedRequests.isEmpty)
    }

    @Test func rejectsPromptExceedingContextLimit() async {
        let orchestrator = MockOrchestrator()
        orchestrator.validResult = false
        let useCase = AgentUseCaseImpl(orchestrator: orchestrator)

        await #expect(throws: AgentUseCaseError.promptExceedsContextLimit) {
            _ = try await useCase.generate(AgentRequest(prompt: "Un prompt muy largo"))
        }
        #expect(orchestrator.receivedRequests.isEmpty)
    }

    @Test func pictureWithoutTextIsValid() async throws {
        let orchestrator = MockOrchestrator()
        let useCase = AgentUseCaseImpl(orchestrator: orchestrator)

        _ = try await useCase.generate(AgentRequest(prompt: "", imageData: Data([1])))

        #expect(orchestrator.receivedRequests.first?.prompt.isEmpty == false)
    }
}

@MainActor
struct OrchestratorTests {

    @Test func delegatesToTheRoutedExpert() async throws {
        let stages = StageLog()
        let runner = MockRunner()
        let facilitator = MockFacilitator()
        let validator = MockValidator()
        runner.stages = stages
        facilitator.stages = stages
        validator.stages = stages
        let orchestrator = GenerativeOrchestrator(
            router: MockRouter(), runner: runner, facilitator: facilitator, validator: validator
        )

        let response = try await orchestrator.generate(AgentRequest(prompt: "Lanza mi app"))

        #expect(runner.receivedExperts == [.marketing])
        #expect(response.routingReason == "Campaign question")
        #expect(stages.names == ["brainstorm", "specialist", "validator"])
        #expect(response.brainstorm?.goal == "Launch the app")
        #expect(!response.wasRevised)
    }

    @Test func incompleteAnswerIsRewrittenOnceWithTheFeedback() async throws {
        let runner = MockRunner()
        let validator = MockValidator()
        validator.verdict = Validation(isComplete: false, feedback: "Add a budget")
        let orchestrator = GenerativeOrchestrator(
            router: MockRouter(), runner: runner, facilitator: MockFacilitator(), validator: validator
        )

        let response = try await orchestrator.generate(AgentRequest(prompt: "Lanza mi app"))

        #expect(runner.receivedFeedback == [nil, "Add a budget"])
        #expect(response.wasRevised)
    }

    @Test func rejectsUnintelligiblePromptBeforeRunningAnExpert() async {
        let router = MockRouter()
        router.result = RoutingResult(expert: .technical, isUnderstandable: false)
        let runner = MockRunner()
        let orchestrator = GenerativeOrchestrator(router: router, runner: runner)

        await #expect(throws: AgentUseCaseError.unintelligiblePrompt) {
            _ = try await orchestrator.generate(AgentRequest(prompt: "asdkjh qweoiu"))
        }
        #expect(runner.receivedExperts.isEmpty)
    }

    @Test func attachedPictureGoesToTheImageAnalyzer() async throws {
        let routing = try await OrchestratorExpert().route(AgentRequest(prompt: "Mira", imageData: Data([1])))

        #expect(routing.expert == .imageAnalyzer)
    }

    @Test func tokenBudgetKeepsRoomForTheResponse() {
        let budget = TokenBudget(contextSize: 4096)

        #expect(budget.responseTokens(fixed: 500, prompt: 500) == 3096)
        #expect(budget.responseTokens(fixed: 2000, prompt: 1500) == nil)
    }

    @Test(arguments: [
        ("presupuesto", true),
        ("plan de lanzamiento", false),
        ("Cronograma.", false),
        ("Un plan de lanzamiento con presupuesto para mi app", false),
        ("", false)
    ])
    func validatorOnlyAcceptsComplaintsAboutTheRequest(quote: String, isGrounded: Bool) {
        let request = "Un plan de lanzamiento con presupuesto para mi app"

        let answer = "Aquí está tu plan de lanzamiento"

        #expect(ResponseValidator.isGrounded(quote, in: request, missingFrom: answer) == isGrounded)
    }

    @Test(arguments: [
        ("Redacta un reporte de bug: la app se cuelga", ExpertKind.technical, ExpertKind.qa),
        ("Encontré un error, ayúdame a documentarlo", .technical, .qa),
        ("Arregla este error de compilación", .technical, .technical),
        ("Mira esto", .imageAnalyzer, .design)
    ])
    func correctsTheRouterChoice(prompt: String, suggested: ExpertKind, expected: ExpertKind) {
        #expect(OrchestratorExpert.expert(for: prompt, suggested: suggested) == expected)
    }

    @Test func toolsStoreArtifactsUpToTheLimit() async throws {
        let collector = ArtifactCollector(limit: 1)
        let artifact = AgentArtifact(kind: .document, title: "Plan", content: "# Plan")

        _ = await collector.add(artifact)
        _ = await collector.add(artifact)

        #expect(await collector.artifacts.count == 1)
    }
}

struct RenderingTests {

    @Test func parsesCodeFencesByLanguage() {
        let blocks = MarkdownParser.blocks(from: "# Título\nTexto\n```Swift\nlet a = 1\n```\n- uno\n2. dos")

        #expect(blocks == [
            .heading(level: 1, text: "Título"),
            .paragraph("Texto"),
            .code(language: "swift", code: "let a = 1"),
            .listItem(marker: "•", text: "uno"),
            .listItem(marker: "2.", text: "dos")
        ])
    }

    @Test func dropsCodeArtifactsAlreadyShownInTheText() {
        let repeated = AgentArtifact(kind: .code(language: "swift"), title: "A.swift", content: "let a = 1\n")
        let new = AgentArtifact(kind: .code(language: "swift"), title: "B.swift", content: "let b = 2")

        let artifacts = [repeated, new].removingCode(shownIn: "Mira:\n```swift\nlet a = 1\n```")

        #expect(artifacts == [new])
    }

    @Test func keepsUnclosedFenceAsCode() {
        #expect(MarkdownParser.blocks(from: "```python\nprint(1)") == [.code(language: "python", code: "print(1)")])
    }

    @Test(arguments: [("¿Cómo puedo guardar datos en mi aplicación?", "es"), ("How do I save data in my app?", "en")])
    func detectsTheResponseLanguage(prompt: String, code: String) {
        #expect(ResponseLanguage.code(for: prompt, preferred: "es-419") == code)
    }

    @Test(arguments: ["swift", "python", "json", "sql", "html", ""])
    func highlightingKeepsTheSource(language: String) {
        let code = "let name = \"a \\\" b\" /* open\n# -- <!-- 0x1F \\"

        let joined = SyntaxHighlighter.tokens(for: code, language: language).map(\.text).joined()

        #expect(joined == code)
    }

    @Test func colorsKeywordsAndComments() {
        let tokens = SyntaxHighlighter.tokens(for: "let a = 1 // uno", language: "swift")

        #expect(tokens.first?.kind == .keyword)
        #expect(tokens.first?.text == "let")
        #expect(tokens.last?.kind == .comment)
        #expect(tokens.last?.text == "// uno")
    }
}

@MainActor
struct ChatViewModelTests {

    @Test func appendsUserMessageThenExpertResponse() async {
        let router = AppRouter()
        let useCase = MockAgentUseCase()
        let dependencies = AppDependencies(router: router, agentUseCase: useCase)
        let viewModel = dependencies.makeChatViewModel()

        viewModel.prompt = "¿Cómo manejo estado en SwiftUI?"
        await viewModel.sendMessage()

        #expect(viewModel.router === router)
        #expect(viewModel.prompt.isEmpty)
        #expect(!viewModel.isGenerating)
        #expect(viewModel.errorMessage == nil)
        #expect(viewModel.messages.map(\.role) == [.user, .assistant])
        #expect(viewModel.messages.last?.content == "Respuesta de prueba")
        #expect(viewModel.messages.last?.response?.expert == .technical)
    }

    @Test func sendsPreviousTurnsAsHistoryAndOpensDetail() async throws {
        let router = AppRouter()
        let useCase = MockAgentUseCase()
        let viewModel = ChatViewModel(router: router, agentUseCase: useCase, fileStore: ArtifactFileStore())

        viewModel.prompt = "Uno"
        await viewModel.sendMessage()
        viewModel.prompt = "Dos"
        await viewModel.sendMessage()
        let messageID = try #require(viewModel.messages.last?.id)
        viewModel.openDetail(of: messageID)

        #expect(useCase.receivedRequests.last?.history == [ConversationTurn(prompt: "Uno", answer: "Respuesta de prueba")])
        #expect(router.current == .responseDetail(messageID: messageID))
    }

    @Test func savesGeneratedDocumentsAsFiles() async throws {
        let useCase = MockAgentUseCase()
        useCase.response = AgentResponse(
            text: "Listo",
            expert: .business,
            artifacts: [AgentArtifact(kind: .document, title: "Plan/1", content: "# Plan")]
        )
        let directory = URL.temporaryDirectory.appending(path: UUID().uuidString)
        let viewModel = ChatViewModel(
            router: AppRouter(),
            agentUseCase: useCase,
            fileStore: ArtifactFileStore(directory: directory)
        )

        viewModel.prompt = "Haz un plan"
        await viewModel.sendMessage()

        let url = try #require(viewModel.messages.last?.response?.artifacts.first?.fileURL)
        #expect(url.lastPathComponent == "Plan1.md")
        #expect(try String(contentsOf: url, encoding: .utf8) == "# Plan")
    }

    @Test func keepsUserMessageAndShowsErrorOnFailure() async {
        let useCase = MockAgentUseCase()
        useCase.errorToThrow = AgentUseCaseError.promptExceedsContextLimit
        let viewModel = ChatViewModel(router: AppRouter(), agentUseCase: useCase, fileStore: ArtifactFileStore())

        viewModel.prompt = "Mensaje con error"
        await viewModel.sendMessage()

        #expect(viewModel.messages.map(\.content) == ["Mensaje con error"])
        #expect(viewModel.errorMessage != nil)
        #expect(!viewModel.isGenerating)
    }
}

@MainActor
struct RootViewModelTests {
    @Test func recheckingAvailabilityKeepsTheCurrentConversationRoute() {
        let availability = MockAvailabilityCheck()
        let router = AppRouter()
        let viewModel = RootViewModel(router: router, availability: availability)
        let detail = AppRoute.responseDetail(messageID: UUID())

        viewModel.validateModelAvailability()
        #expect(router.root == .chat)
        router.push(detail)

        viewModel.validateModelAvailability()
        #expect(router.current == detail)

        availability.reason = .modelNotReady
        viewModel.validateModelAvailability()
        #expect(router.current == .error(.modelNotReady))
        #expect(router.path.isEmpty)
    }
}

@MainActor
private final class MockAvailabilityCheck: ModelAvailabilityChecking {
    var reason: ModelUnavailableReason?

    func unavailableReason() -> ModelUnavailableReason? {
        reason
    }
}
