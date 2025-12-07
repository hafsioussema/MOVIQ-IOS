import Foundation

class MemeService {
    static let shared = MemeService()
    private init() {}
    
    // MARK: - Generate AI Meme
    func generateAiMeme(tmdbId: Int, tmdbType: String, templateId: String, tone: String? = nil) async throws -> Meme {
        let request = GenerateAiMemeRequest(
            tmdbId: tmdbId,
            tmdbType: tmdbType,
            templateId: templateId,
            tone: tone
        )
        let body = try JSONEncoder().encode(request)
        
        return try await APIService.shared.makeRequest(
            endpoint: "/memes/generate",
            method: "POST",
            body: body
        )
    }
    
    // MARK: - Create Manual Meme
    func createManualMeme(request: CreateManualMemeRequest) async throws -> Meme {
        let body = try JSONEncoder().encode(request)
        
        return try await APIService.shared.makeRequest(
            endpoint: "/memes/create-manual",
            method: "POST",
            body: body
        )
    }
    
    // MARK: - Get Community Memes
    func getCommunityMemes(page: Int = 1, limit: Int = 20) async throws -> PaginatedMemes {
        return try await APIService.shared.makeRequest(
            endpoint: "/memes/community?page=\(page)&limit=\(limit)",
            method: "GET"
        )
    }
    
    // MARK: - Get My Memes
    func getMyMemes(page: Int = 1, limit: Int = 20) async throws -> PaginatedMemes {
        return try await APIService.shared.makeRequest(
            endpoint: "/memes/my?page=\(page)&limit=\(limit)",
            method: "GET"
        )
    }
    
    // MARK: - Like Meme
    func likeMeme(memeId: String) async throws -> Meme {
        return try await APIService.shared.makeRequest(
            endpoint: "/memes/\(memeId)/like",
            method: "POST"
        )
    }
    
    // MARK: - Share Meme
    func shareMeme(memeId: String) async throws -> Meme {
        return try await APIService.shared.makeRequest(
            endpoint: "/memes/\(memeId)/share",
            method: "POST"
        )
    }
    
    // MARK: - Get Templates
    func getTemplates() async throws -> [MemeTemplate] {
        return try await APIService.shared.makeRequest(
            endpoint: "/memes/templates",
            method: "GET"
        )
    }
    
    // MARK: - Search TMDB Content
    func searchTmdbContent(query: String, type: String = "all") async throws -> TmdbSearchResult {
        let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        return try await APIService.shared.makeRequest(
            endpoint: "/memes/search-content?query=\(encodedQuery)&type=\(type)",
            method: "GET"
        )
    }
}
