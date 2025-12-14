import Foundation

class GamificationAPI {
    static let shared = GamificationAPI()
    
    private init() {}
    
    // MARK: - Get Profile
    func getProfile() async throws -> GamificationProfile {
        return try await APIService.shared.makeRequest(endpoint: "/gamification/profile")
    }
    
    // MARK: - Get All Achievements
    func getAllAchievements() async throws -> [Achievement] {
        return try await APIService.shared.makeRequest(endpoint: "/gamification/achievements")
    }
    
    // MARK: - Get All Badges
    func getAllBadges() async throws -> [Badge] {
        return try await APIService.shared.makeRequest(endpoint: "/gamification/badges")
    }
    
    // MARK: - Get Collection
    func getCollection() async throws -> [CollectionSet] {
        return try await APIService.shared.makeRequest(endpoint: "/gamification/collection")
    }
    
    // MARK: - Equip Badge
    func equipBadge(userId: String, badgeId: String) async throws {
        let body: [String: String] = [
            "userId": userId,
            "badgeId": badgeId
        ]
        
        let jsonData = try JSONEncoder().encode(body)
        
        // We expect Void or success response, makeRequest expects Decodable.
        let _: GamificationEmptyResponse = try await APIService.shared.makeRequest(
            endpoint: "/gamification/equip-badge",
            method: "POST",
            body: jsonData
        )
    }
}

// Helper for loose JSON decoding if needed, or we can just ignore result
private struct GamificationEmptyResponse: Codable {}
