import Foundation

class TvdbService {
    static let shared = TvdbService()
    
    private init() {}
    
    func search(query: String) async throws -> [TvdbMediaResult] {
        var components = URLComponents()
        components.queryItems = [
            URLQueryItem(name: "q", value: query)
        ]
        
        guard let encodedQuery = components.percentEncodedQuery else {
            print("❌ Failed to encode query: '\(query)'")
            throw APIError.invalidURL
        }
        
        let endpoint = "/tvdb/search?\(encodedQuery)"
        print("🛠️ Generated endpoint: '\(endpoint)'")
        return try await APIService.shared.makeRequest(endpoint: endpoint, method: "GET")
    }
    
    func getCharacters(type: String, mediaId: String) async throws -> [TvdbCharacterResult] {
        let endpoint = "/tvdb/\(type)/\(mediaId)/characters"
        let results: [TvdbCharacterResult] = try await APIService.shared.makeRequest(endpoint: endpoint, method: "GET")
        
        // Filter out characters with no name
        return results.filter { $0.name != nil && !$0.name!.isEmpty }
    }
}
