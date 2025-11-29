import Foundation

@MainActor
class AICharacterChatViewModel: ObservableObject {
    @Published var messages: [AiCharacterChatMessage] = []
    @Published var character: AiCharacter?
    @Published var inputText: String = ""
    @Published var isTyping: Bool = false
    @Published var isLoadingHistory: Bool = false
    @Published var errorMessage: String?
    
    @Published var currentUser: UserProfile?
    
    private let service: AiCharacterService
    private var characterId: String?
    
    init(service: AiCharacterService = .shared) {
        self.service = service
    }
    
    func initialize(characterId: String) async {
        if self.characterId == characterId && !messages.isEmpty { return }
        self.characterId = characterId
        await fetchCurrentUser()
        await loadHistory(characterId: characterId)
        connectSocket(characterId: characterId)
    }
    
    private func fetchCurrentUser() async {
        do {
            currentUser = try await AuthService.shared.getUserProfile()
        } catch {
            print("Failed to fetch user profile: \(error)")
        }
    }
    
    private func loadHistory(characterId: String) async {
        isLoadingHistory = true
        errorMessage = nil
        do {
            let history = try await service.getChatWithCharacter(characterId: characterId)
            messages = history.messages
            character = history.character
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoadingHistory = false
    }
    
    private func connectSocket(characterId: String) {
        guard let token = AuthService.shared.getToken() else {
            errorMessage = "Not authenticated"
            return
        }
        
        AICharacterSocketManager.shared.connect(
            token: token,
            onMessage: { [weak self] incomingCharacterId, content in
                Task { @MainActor in
                    guard let self = self, incomingCharacterId == characterId else { return }
                    let msg = AiCharacterChatMessage(
                        id: UUID().uuidString,
                        role: "assistant",
                        content: content,
                        createdAt: ISO8601DateFormatter().string(from: Date())
                    )
                    self.isTyping = false
                    self.messages.append(msg)
                }
            },
            onError: { [weak self] error in
                Task { @MainActor in
                    self?.errorMessage = error
                }
            }
        )
    }
    
    func sendMessage() {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, let characterId = characterId else { return }
        
        inputText = ""
        
        let userMessage = AiCharacterChatMessage(
            id: UUID().uuidString,
            role: "user",
            content: text,
            createdAt: ISO8601DateFormatter().string(from: Date())
        )
        messages.append(userMessage)
        isTyping = true
        
        AICharacterSocketManager.shared.sendMessage(characterId: characterId, message: text)
    }
    
    deinit {
        AICharacterSocketManager.shared.disconnect()
    }
}
