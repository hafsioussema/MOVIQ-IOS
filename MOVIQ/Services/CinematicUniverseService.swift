import Foundation

class CinematicUniverseService {
    static let shared = CinematicUniverseService()
    
    private let apiService = APIService.shared
    
    private init() {}
    
    // MARK: - Explore by Production Company
    func exploreByProductionCompany(companyId: Int, limit: Int = 20) async throws -> ProductionCompanyExploration {
        let endpoint = "/api/recommendations/universe/production-company/\(companyId)?limit=\(limit)"
        return try await apiService.makeRequest(endpoint: endpoint, method: "GET")
    }
    
    // MARK: - Explore by Writer
    func exploreByWriter(writerId: Int, limit: Int = 20) async throws -> WriterExploration {
        let endpoint = "/api/recommendations/universe/writer/\(writerId)?limit=\(limit)"
        return try await apiService.makeRequest(endpoint: endpoint, method: "GET")
    }
    
    // MARK: - Find Cinematic Cousins
    func findCinematicCousins(movieId: String, limit: Int = 10) async throws -> CinematicCousins {
        let endpoint = "/api/recommendations/universe/cousins/\(movieId)?limit=\(limit)"
        return try await apiService.makeRequest(endpoint: endpoint, method: "GET")
    }
    
    // MARK: - Get Cinematic Universe Visualization
    func getCinematicUniverse(companyId: Int? = nil, writerId: Int? = nil, limit: Int = 30) async throws -> CinematicUniverse {
        var endpoint = "/api/recommendations/universe/visualization?limit=\(limit)"
        if let companyId = companyId {
            endpoint += "&companyId=\(companyId)"
        }
        if let writerId = writerId {
            endpoint += "&writerId=\(writerId)"
        }
        return try await apiService.makeRequest(endpoint: endpoint, method: "GET")
    }
}

