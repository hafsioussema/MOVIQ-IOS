import Foundation

struct AiCharacter: Codable, Identifiable {
    let id: String
    let name: String
    let sourceMedia: String
    let tmdbId: Int
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case name
        case sourceMedia = "source_media"
        case tmdbId = "tmdb_id"
    }
}

struct AiCharacterChatListItem: Codable, Identifiable {
    let chatId: String
    let character: AiCharacter
    let lastMessage: String?
    let lastMessageRole: String?
    let lastMessageAt: String?
    
    var id: String { chatId }
}

struct AiCharacterChatMessage: Codable, Identifiable {
    let id: String
    let role: String
    let content: String
    let createdAt: String
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case role
        case content
        case createdAt
    }
}

struct AiCharacterChatWithHistory: Codable {
    let chatId: String
    let character: AiCharacter
    let messages: [AiCharacterChatMessage]
}

struct CreateAiCharacterRequest: Codable {
    let name: String
    let sourceMedia: String
    let tmdbId: Int
    
    enum CodingKeys: String, CodingKey {
        case name
        case sourceMedia = "source_media"
        case tmdbId = "tmdb_id"
    }
}
