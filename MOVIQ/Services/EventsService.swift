import Foundation

class EventsService {
    static let shared = EventsService()
    
    private let baseURL = "\(AppConfig.baseURL)/api/events"
    private let session = URLSession.shared
    
    private init() {}
    
    // MARK: - Get All Events
    func getAllEvents(status: EventStatus? = nil, type: EventType? = nil) async throws -> [Event] {
        var endpoint = ""
        var queryItems: [URLQueryItem] = []
        
        if let status = status {
            // Map French status to English for API
            let statusMap: [EventStatus: String] = [
                .upcoming: "UPCOMING",
                .ongoing: "ONGOING",
                .finished: "FINISHED"
            ]
            queryItems.append(URLQueryItem(name: "status", value: statusMap[status] ?? status.rawValue))
        }
        if let type = type {
            // Map French type to English for API
            let typeMap: [EventType: String] = [
                .oscars: "OSCARS",
                .goldenGlobes: "GOLDEN_GLOBES",
                .cesar: "CESAR"
            ]
            queryItems.append(URLQueryItem(name: "type", value: typeMap[type] ?? type.rawValue))
        }
        
        // Cache busting
        queryItems.append(URLQueryItem(name: "_t", value: "\(Date().timeIntervalSince1970)"))
        
        if !queryItems.isEmpty {
            var components = URLComponents(string: baseURL)
            components?.queryItems = queryItems
            endpoint = components?.url?.absoluteString ?? baseURL
        } else {
            endpoint = baseURL
        }
        
        return try await makeRequest(endpoint: endpoint)
    }
    
    // MARK: - Get Events by Status
    func getEventsByStatus(_ status: EventStatus) async throws -> [Event] {
        // Map French status to English for API
        let statusMap: [EventStatus: String] = [
            .upcoming: "UPCOMING",
            .ongoing: "ONGOING",
            .finished: "FINISHED"
        ]
        let statusValue = statusMap[status] ?? status.rawValue
        let endpoint = "\(baseURL)/status/\(statusValue)"
        return try await makeRequest(endpoint: endpoint)
    }
    
    // MARK: - Get Event by ID
    func getEventById(_ eventId: String) async throws -> Event {
        let endpoint = "\(baseURL)/\(eventId)"
        return try await makeRequest(endpoint: endpoint)
    }
    
    // MARK: - Get Event Details
    func getEventDetails(_ eventId: String) async throws -> EventDetails {
        let endpoint = "\(baseURL)/\(eventId)/details?_t=\(Date().timeIntervalSince1970)"
        return try await makeRequest(endpoint: endpoint)
    }
    
    // MARK: - Get Categories by Event
    func getCategoriesByEvent(_ eventId: String) async throws -> [AwardCategory] {
        let endpoint = "\(baseURL)/\(eventId)/categories"
        return try await makeRequest(endpoint: endpoint)
    }
    
    // MARK: - Get Nominations by Category
    func getNominationsByCategory(_ categoryId: String) async throws -> [AwardNomination] {
        let endpoint = "\(baseURL)/categories/\(categoryId)/nominations"
        return try await makeRequest(endpoint: endpoint)
    }
    
    // MARK: - Make Prediction
    func makePrediction(_ request: MakePredictionRequest) async throws -> UserEventParticipation {
        let endpoint = "\(baseURL)/predictions"
        return try await makeRequest(endpoint: endpoint, method: "POST", body: request)
    }
    
    // MARK: - Get User Predictions
    func getUserPredictions(userId: String, eventId: String) async throws -> UserPredictions {
        let endpoint = "\(baseURL)/users/\(userId)/predictions/\(eventId)"
        return try await makeRequest(endpoint: endpoint)
    }
    
    // MARK: - Get My Predictions
    func getMyPredictions(eventId: String) async throws -> UserPredictions {
        let endpoint = "\(baseURL)/me/predictions/\(eventId)"
        return try await makeRequest(endpoint: endpoint)
    }
    
    // MARK: - Get Event Leaderboard
    func getEventLeaderboard(eventId: String, limit: Int = 50) async throws -> [LeaderboardEntry] {
        var components = URLComponents(string: "\(baseURL)/\(eventId)/leaderboard")
        components?.queryItems = [URLQueryItem(name: "limit", value: "\(limit)")]
        let endpoint = components?.url?.absoluteString ?? "\(baseURL)/\(eventId)/leaderboard"
        return try await makeRequest(endpoint: endpoint)
    }
    
    // MARK: - Get My Participation
    func getMyParticipation(eventId: String) async throws -> UserEventParticipation? {
        let endpoint = "\(baseURL)/me/participation/\(eventId)"
        return try? await makeRequest(endpoint: endpoint)
    }
    
    // MARK: - Refresh Events (Scraping)
    func refreshEvents() async throws -> [RefreshResult] {
        let endpoint = "\(baseURL)/refresh"
        return try await makeRequest(endpoint: endpoint, method: "POST")
    }
    
    // MARK: - Make Request Helper
    private func makeRequest<T: Codable>(
        endpoint: String,
        method: String = "GET",
        body: (any Codable)? = nil
    ) async throws -> T {
        guard let url = URL(string: endpoint) else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Attach access token from AuthService
        if let token = AuthService.shared.getToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        if let body = body {
            request.httpBody = try JSONEncoder().encode(body)
        }
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.networkError(NSError(domain: "", code: -1))
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            // Try to decode server error message
            // Try to decode server error message
            if let errorJson = try? JSONDecoder().decode(APIErrorResponse.self, from: data) {
                // Throw a custom error with the server message
                throw NSError(domain: "MOVIQ.APIError", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: errorJson.message])
            }

            throw APIError.httpError(httpResponse.statusCode)
        }
        
        // Handle empty response for Optional types
        if data.isEmpty {
            // Force strict type checking or just return nil decoding attempt ?
            // Since we can't easily return nil here generically for T: Codable...
            // We check if it's supposed to be empty.
            // A simple empty JSON object might be valid for some, but "" is not valid JSON.
            // If T is optional, we might want to allow it.
            // Best hack for now: try to decode empty JSON if data is empty, or throw specific error?
            // Actually, if data is empty, let's treat it as valid JSON "null" if we can,
            // or return a new empty object if applicable?
            // Safer: if empty, try to decode from "null" string
            if let _ = T.self as? AnyOptional.Type {
                 return try JSONDecoder().decode(T.self, from: "null".data(using: .utf8)!)
            }
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            print("Decoding Error for \(T.self): \(error)")
            if let jsonString = String(data: data, encoding: .utf8) {
                print("Raw JSON response: \(jsonString)")
            }
            throw error
        }
    }
}

struct RefreshResult: Codable {
    let event: String
    let status: String
    let error: String?
}

// Check for optional type
protocol AnyOptional {
    static var wrappedType: Any.Type { get }
}

extension Optional: AnyOptional {
    static var wrappedType: Any.Type {
        return Wrapped.self
    }
}

struct APIErrorResponse: Codable {
    let message: String
}

