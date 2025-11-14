import Foundation

// MARK: - Movie Model
struct Movie: Codable, Identifiable {
    let id: String
    let title: String
    let synopsis: String
    let genre: [String]
    let duration: Int // en minutes
    let releaseDate: String
    let posterUrl: String
    let backdropUrl: String?
    let rating: Double
    let actors: [String]
    let director: String?
    let tmdbId: Int?
    let trailerUrl: String?
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case title
        case synopsis
        case genre
        case duration
        case releaseDate
        case posterUrl
        case backdropUrl
        case rating
        case actors
        case director
        case tmdbId
        case trailerUrl
    }
}

// MARK: - User Taste Profile
struct UserTasteProfile: Codable, Identifiable {
    let id: String
    let userId: String
    let preferredGenres: [String]
    let preferredActors: [String]
    let preferredAmbiance: [String] // ex: ["dark", "romantic", "action"]
    let dominantEmotion: [String] // ex: ["happy", "sad", "excited"]
    let watchingPreferences: WatchingPreferences
    let createdAt: String
    let updatedAt: String
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case userId
        case preferredGenres
        case preferredActors
        case preferredAmbiance
        case dominantEmotion
        case watchingPreferences
        case createdAt
        case updatedAt
    }
}

struct WatchingPreferences: Codable {
    let maxDuration: Int? // en minutes
    let watchingHours: [Int]? // ex: [19, 20, 21, 22] pour soirée
    let watchingDays: [String]? // ex: ["Friday", "Saturday"]
    let minRating: Double?
}

// MARK: - Recommendation Request
struct RecommendationRequest: Codable {
    let mood: String? // ex: "happy", "relaxed", "excited"
    let availableTime: Int? // en minutes
    let excludeGenres: [String]?
    let includeGenres: [String]?
    let limit: Int = 5
}

// MARK: - Recommendation Response
struct RecommendationResponse: Codable {
    let movies: [Movie]
    let reason: String
    let matchScore: Double // 0.0 to 1.0
}

// MARK: - Movie Review/Critique
struct MovieReview: Codable, Identifiable {
    let id: String
    let userId: String
    let movieId: String
    let rating: Double // 1-5
    let emotion: String // ex: "happy", "sad", "excited"
    let review: String
    let watchedAt: String
    let duration: Int // temps regardé en minutes
    let createdAt: String
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case userId
        case movieId
        case rating
        case emotion
        case review
        case watchedAt
        case duration
        case createdAt
    }
}

// MARK: - Watching History
struct WatchingHistory: Codable, Identifiable {
    let id: String
    let userId: String
    let movieId: String
    let movie: Movie?
    let startedAt: String
    let finishedAt: String?
    let watchedPercentage: Int // 0-100
    let createdAt: String
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case userId
        case movieId
        case movie
        case startedAt
        case finishedAt
        case watchedPercentage
        case createdAt
    }
}

// MARK: - Viewing Statistics
struct ViewingStatistics: Codable {
    let totalMoviesWatched: Int
    let totalHoursWatched: Double
    let favoriteGenre: String?
    let averageRating: Double
    let dominantMood: String?
    let mostWatchedActor: String?
    let streakDays: Int // jours consécutifs de visionnage
    let genreBreakdown: [String: Int] // genre -> nombre de films
    let moodTrend: [String: Int] // mood -> nombre de fois
    let monthlyWatchedMovies: [Int] // 12 derniers mois
}

// MARK: - Quick Discovery/Quick Suggestion
struct QuickSuggestion: Codable {
    let movie: Movie
    let reason: String
    let matchPercentage: Int
}

// MARK: - Chat Message for Chatbot
struct ChatMessage: Identifiable {
    let id = UUID()
    let content: String
    let isFromUser: Bool
    let timestamp: Date
    var movieSuggestions: [Movie]? = nil
    var metadata: [String: Any]? = nil
}

// MARK: - Chatbot Request/Response
struct ChatbotRequest: Codable {
    let message: String
    let conversationId: String?
}

struct ChatbotResponse: Codable {
    let reply: String
    let movieSuggestions: [Movie]?
    let conversationId: String
    let action: ChatbotAction?
}

enum ChatbotAction: String, Codable {
    case showMovie
    case showGenre
    case showRecommendations
    case playTrailer
    case none
}

// MARK: - Visual Search/Image Analysis
struct ImageAnalysisRequest: Codable {
    let imageBase64: String
    let analysisType: String // "actor", "movie", "ambiance"
}

struct ImageAnalysisResponse: Codable {
    let detectedItems: [String]
    let suggestedMovies: [Movie]
    let confidence: Double // 0.0 to 1.0
    let ambiance: String?
}

// MARK: - Favorites List
struct FavoritesList: Codable, Identifiable {
    let id: String
    let userId: String
    let name: String
    let description: String?
    let movies: [String] // IDs des films
    let createdAt: String
    var isPublic: Bool = false
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case userId
        case name
        case description
        case movies
        case createdAt
        case isPublic
    }
}
