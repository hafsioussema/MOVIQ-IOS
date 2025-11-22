import Foundation

// MARK: - Roulette Models

struct RouletteMovieResponse: Codable {
    let movie: Movie
    let hasMore: Bool
    let remainingCount: Int?
    
    enum CodingKeys: String, CodingKey {
        case movie
        case hasMore
        case remainingCount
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

