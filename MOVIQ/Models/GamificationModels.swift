import Foundation

// MARK: - Gamification Models

struct Achievement: Codable, Identifiable, Equatable {
    let id: String
    let title: String
    let description: String
    let iconUrl: String
    let category: String // GAMEPLAY, SOCIAL, COLLECTION
    let condition: AchievementCondition?
    let reward: AchievementReward?
}

struct AchievementCondition: Codable, Equatable {
    let type: String
    let target: Int
    let gameMode: String?
}

struct AchievementReward: Codable, Equatable {
    let xp: Int
    let badgeId: String?
    let cardRandomRarity: String?
}

struct Badge: Codable, Identifiable, Equatable {
    let id: String
    let name: String
    let iconUrl: String
    let rarity: String // COMMON, RARE, EPIC, LEGENDARY
}

struct Card: Codable, Identifiable, Equatable {
    let id: String
    let title: String
    let imageUrl: String
    let rarity: String // COMMON, RARE, EPIC, LEGENDARY
    let collectionSetId: String
    let type: String // MOVIE_POSTER, SCENE, CHARACTER
}

struct CollectionSet: Codable, Identifiable, Equatable {
    let id: String
    let name: String
    let cardIds: [String]
    let completionReward: CompletionReward?
    let cards: [Card]? // Optional, enriched data
}

struct CompletionReward: Codable, Equatable {
    let badgeId: String
    let xp: Int
}

struct GamificationProfile: Codable, Equatable {
    let stats: GamificationUserStats
    let equippedBadge: Badge?
    let badges: [Badge]
    let achievements: [Achievement]
    let collectionCards: [UserCard]
    let collectionCount: Int
}

struct UserCard: Codable, Equatable {
    let cardId: String
    let acquiredAt: String
    let isNew: Bool
}

struct GamificationUserStats: Codable, Equatable {
    let xp: Int
    let level: Int
}

struct GamificationGameResult: Codable, Equatable {
    let xpGained: Int
    let levelUp: Bool
    let currentLevel: Int
    let achievementsUnlocked: [Achievement]
    let droppedCard: Card?
}
