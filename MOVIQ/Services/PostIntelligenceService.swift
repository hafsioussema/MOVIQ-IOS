import Foundation

class PostIntelligenceService {
    static let shared = PostIntelligenceService()
    
    private init() {}
    
    func searchMovies(query: String) async throws -> [MovieSearchResult] {
        let movies: [MovieSearchResult] = try await APIService.shared.makeRequest(
            endpoint: "/post-intelligence/movies?query=\(query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")",
            method: "GET"
        )
        return movies
    }
    
    func getGifSuggestions(mood: String?, tags: [String]) async throws -> [String] {
        var queryItems: [String] = []
        if let mood = mood {
            queryItems.append("mood=\(mood)")
        }
        for tag in tags {
            queryItems.append("tags=\(tag)")
        }
        
        let queryString = queryItems.isEmpty ? "" : "?" + queryItems.joined(separator: "&")
        
        let gifs: [String] = try await APIService.shared.makeRequest(
            endpoint: "/post-intelligence/gifs\(queryString)",
            method: "GET"
        )
        return gifs
    }
    
    func generateSmartTags(text: String) async throws -> [String] {
        let request = GenerateTagsRequest(text: text)
        let encoder = JSONEncoder()
        let jsonData = try encoder.encode(request)
        
        let tags: [String] = try await APIService.shared.makeRequest(
            endpoint: "/post-intelligence/tags",
            method: "POST",
            body: jsonData
        )
        return tags
    }
}
