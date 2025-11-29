import Foundation

class AiCharacterService {
    static let shared = AiCharacterService()
    
    func getUserChats() async throws -> [AiCharacterChatListItem] {
        try await APIService.shared.makeRequest(endpoint: "/characters/chats")
    }
    
    func getChatWithCharacter(characterId: String, limit: Int = 50) async throws -> AiCharacterChatWithHistory {
        try await APIService.shared.makeRequest(endpoint: "/characters/\(characterId)/chat?limit=\(limit)")
    }
    
    func createCharacter(request: CreateAiCharacterRequest) async throws -> AiCharacter {
        let body = try JSONEncoder().encode(request)
        return try await APIService.shared.makeRequest(
            endpoint: "/characters",
            method: "POST",
            body: body
        )
    }
}
