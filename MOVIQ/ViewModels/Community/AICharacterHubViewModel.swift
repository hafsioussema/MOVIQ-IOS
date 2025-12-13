import Foundation

@MainActor
class AICharacterHubViewModel: ObservableObject {
    @Published var chats: [AiCharacterChatListItem] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    private let service: AiCharacterService
    
    init(service: AiCharacterService = .shared) {
        self.service = service
    }
    
    func loadChats() {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let result = try await service.getUserChats()
                self.chats = result
            } catch {
                self.errorMessage = error.localizedDescription
                self.chats = []
            }
            self.isLoading = false
        }
    }
}
