import Foundation

// MARK: - Roulette Models

struct RouletteCooldown: Codable {
    let active: Bool
    let remainingTimeMs: Int
    let hours: Int
    let minutes: Int
    let seconds: Int
    let canSwipeAgainAt: String
}

struct RouletteMovieResponse: Codable {
    let movie: Movie?
    let hasMore: Bool
    let remainingCount: Int?
    let cooldown: RouletteCooldown?
    
    enum CodingKeys: String, CodingKey {
        case movie
        case hasMore
        case remainingCount
        case cooldown
    }
}

struct SwipeMovieRequest: Codable {
    let movieId: String
    let action: SwipeAction
    
    enum CodingKeys: String, CodingKey {
        case movieId
        case action
    }
}

enum SwipeAction: String, Codable {
    case like
    case dislike
    case saveForLater = "save_for_later"
}

struct RouletteStats: Codable {
    let totalLikes: Int
    let totalDislikes: Int
    let preferredGenres: [String: Int]?
    let preferredDuration: Int?
    let lastSwipeAt: String?
    
    enum CodingKeys: String, CodingKey {
        case totalLikes
        case totalDislikes
        case preferredGenres
        case preferredDuration
        case lastSwipeAt
    }
}

// MARK: - Session Statistics
struct SessionStats: Codable {
    let likes: Int
    let dislikes: Int
    let saved: Int
    let totalSwipes: Int
    let preferredGenres: [String]
    
    init(likes: Int = 0, dislikes: Int = 0, saved: Int = 0, totalSwipes: Int = 0, preferredGenres: [String] = []) {
        self.likes = likes
        self.dislikes = dislikes
        self.saved = saved
        self.totalSwipes = totalSwipes
        self.preferredGenres = preferredGenres
    }
}

// MARK: - Confidence Scores
struct ConfidenceScores: Codable {
    let genres: Int
    let themes: Int
    let tone: Int
    let overall: Int
    
    enum CodingKeys: String, CodingKey {
        case genres
        case themes
        case tone
        case overall
    }
}

// MARK: - Data Points
struct DataPoints: Codable {
    let totalSwipes: Int?
    let likes: Int?
    let dislikes: Int?
    let averageRating: Double?
    let mostLikedGenre: String?
    
    enum CodingKeys: String, CodingKey {
        case totalSwipes
        case likes
        case dislikes
        case averageRating
        case mostLikedGenre
    }
}

// MARK: - Preference Insights
struct PreferenceInsights: Codable {
    let preferredGenres: [String]
    let preferredThemes: [String]
    let preferredTone: String
    let preferredDuration: String
    let preferredRating: String
    let preferredEra: [String]
    let personalityProfile: String
    let recommendations: [String]
    let analysisReasoning: String
    let keyObservations: [String]
    let confidenceScores: ConfidenceScores?
    let dataPoints: DataPoints?
    
    enum CodingKeys: String, CodingKey {
        case preferredGenres
        case preferredThemes
        case preferredTone
        case preferredDuration
        case preferredRating
        case preferredEra
        case personalityProfile
        case recommendations
        case analysisReasoning
        case keyObservations
        case confidenceScores
        case dataPoints
    }
}

// MARK: - Analyze Preferences Response
struct AnalyzePreferencesResponse: Codable {
    let success: Bool
    let message: String
    let insights: PreferenceInsights
    
    enum CodingKeys: String, CodingKey {
        case success
        case message
        case insights
    }
}


