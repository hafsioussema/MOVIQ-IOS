import Foundation

// MARK: - Templates
struct MemeTemplate: Codable, Identifiable {
    let id: String
    let name: String
    let url: String
    let width: Int
    let height: Int
    let box_count: Int
}

// MARK: - Request Models
struct GenerateAiMemeRequest: Codable {
    let tmdbId: Int
    let tmdbType: String // "movie" or "tv"
    let templateId: String
    let tone: String?
}

struct CreateManualMemeRequest: Codable {
    let tmdbId: Int
    let tmdbType: String
    let title: String
    let posterPath: String?
    let templateId: String
    let templateName: String
    let captions: [String: String]
    let memeUrl: String?
    let isPublic: Bool
}

// MARK: - Response Models
struct Meme: Codable, Identifiable {
    let _id: String
    let userId: String
    let tmdbId: Int
    let tmdbType: String
    let title: String
    let posterPath: String?
    let templateId: String
    let templateName: String
    let captions: [String: String]? // Made optional for manual memes without captions
    let memeUrl: String
    let creationMethod: String // "ai" or "manual"
    let isPublic: Bool
    let likes: Int
    let shares: Int
    let createdAt: String?
    let updatedAt: String?
    
    var id: String { _id }
    
    var fullMemeUrl: String {
        if memeUrl.hasPrefix("http") {
            return memeUrl
        }
        return APIService.shared.baseURL + memeUrl
    }
}

struct PaginatedMemes: Codable {
    let memes: [Meme]
    let total: Int
    let page: Int
    let limit: Int
    let hasMore: Bool
}

struct TmdbContent: Codable, Identifiable {
    let id: Int
    let title: String?
    let name: String?
    let poster_path: String?
    let backdrop_path: String?
    let overview: String?
    let media_type: String
    let release_date: String?
    let first_air_date: String?
    
    var displayTitle: String {
        title ?? name ?? "Unknown"
    }
    
    var displayDate: String {
        release_date ?? first_air_date ?? ""
    }
    
    var posterUrl: String? {
        guard let path = poster_path else { return nil }
        return "https://image.tmdb.org/t/p/w500\(path)"
    }
}

struct TmdbSearchResult: Codable {
    let results: [TmdbContent]
}
