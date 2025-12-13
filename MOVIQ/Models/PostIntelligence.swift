import Foundation

struct MovieSearchResult: Codable, Identifiable {
    let id: Int
    let title: String
    let poster: String?
    let releaseDate: String?
    let overview: String?
    let rating: Double?
}

struct GifSuggestion: Codable {
    let url: String
}

struct TagSuggestion: Codable {
    let tags: [String]
}

struct GenerateTagsRequest: Codable {
    let text: String
}
