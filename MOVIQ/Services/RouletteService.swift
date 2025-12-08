import Foundation

enum RouletteError: Error {
    case cooldown(RouletteCooldown)
}

// Helper struct to parse error responses with cooldown
private struct ErrorResponseWithCooldown: Codable {
    let message: String?
    let error: String?
    let statusCode: Int?
    let cooldown: RouletteCooldown?
}

class RouletteService {
    static let shared = RouletteService()
    
    private let baseURL = "\(AppConfig.baseURL)/api"
    private let session = URLSession.shared
    
    private init() {}
    
    // MARK: - Make Request Helper
    private func makeRequest<T: Codable>(
        endpoint: String,
        method: String = "GET",
        body: Data? = nil
    ) async throws -> T {
        guard let url = URL(string: baseURL + endpoint) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        // Attach access token from AuthService
        if let token = AuthService.shared.getToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        if let body = body {
            request.httpBody = body
        }

        // Retry logic for transient network errors
        let maxAttempts = 3
        var attempt = 0
        var lastNetworkError: Error?

        while attempt < maxAttempts {
            do {
                let (data, response) = try await session.data(for: request)
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    throw APIError.networkError(NSError(domain: "", code: -1))
                }
                
                if httpResponse.statusCode == 200 || httpResponse.statusCode == 201 {
                    let decoder = JSONDecoder()
                    return try decoder.decode(T.self, from: data)
                } else if httpResponse.statusCode == 400 {
                    // Check if this is a cooldown error
                    if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let message = json["message"] as? String,
                       message.contains("Limite quotidienne") {
                        // Try to parse cooldown info from error response
                        let decoder = JSONDecoder()
                        if let errorResponse = try? decoder.decode(ErrorResponseWithCooldown.self, from: data),
                           let cooldown = errorResponse.cooldown {
                            throw RouletteError.cooldown(cooldown)
                        }
                        // If no cooldown info, create a default one
                        let defaultCooldown = RouletteCooldown(
                            active: true,
                            remainingTimeMs: 86400000,
                            hours: 24,
                            minutes: 0,
                            seconds: 0,
                            canSwipeAgainAt: Date(timeIntervalSinceNow: 86400).ISO8601Format()
                        )
                        throw RouletteError.cooldown(defaultCooldown)
                    }
                    throw APIError.httpError(400)
                } else if httpResponse.statusCode == 401 {
                    // Unauthorized - token might be expired
                    throw APIError.httpError(401)
                } else if httpResponse.statusCode == 404 {
                    // No movies available or limit reached (handled by return type usually, but if backend throws 404...)
                    // Backend returns 200 with cooldown now for expected cases, but might still return 404 for empty list
                    throw APIError.httpError(404)
                } else {
                    throw APIError.httpError(httpResponse.statusCode)
                }
            } catch let error as APIError {
                if attempt < maxAttempts - 1 {
                    attempt += 1
                    lastNetworkError = error
                    try? await Task.sleep(nanoseconds: 1_000_000_000) // Wait 1 second
                    continue
                } else {
                    throw error
                }
            } catch {
                if attempt < maxAttempts - 1 {
                    attempt += 1
                    lastNetworkError = error
                    try? await Task.sleep(nanoseconds: 1_000_000_000)
                    continue
                } else {
                    throw APIError.networkError(error)
                }
            }
        }
        
        throw lastNetworkError ?? APIError.networkError(NSError(domain: "", code: -1))
    }
    
    // MARK: - Get Next Movie
    func getNextMovie(excludeMovieId: String? = nil) async throws -> Movie {
        var endpoint = "/roulette/next"
        if let excludeId = excludeMovieId {
            endpoint += "?exclude=\(excludeId)"
        }
        let response: RouletteMovieResponse = try await makeRequest(
            endpoint: endpoint,
            method: "GET"
        )
        
        if let cooldown = response.cooldown, cooldown.active {
            throw RouletteError.cooldown(cooldown)
        }
        
        guard let movie = response.movie else {
            throw APIError.httpError(404)
        }
        
        return movie
    }
    
    // MARK: - Swipe Movie
    func swipeMovie(movieId: String, action: SwipeAction) async throws -> RouletteMovieResponse {
        let request = SwipeMovieRequest(movieId: movieId, action: action)
        
        guard let jsonData = try? JSONEncoder().encode(request) else {
            throw APIError.invalidURL
        }
        
        let response: RouletteMovieResponse = try await makeRequest(
            endpoint: "/roulette/swipe",
            method: "POST",
            body: jsonData
        )
        
        if let cooldown = response.cooldown, cooldown.active {
            throw RouletteError.cooldown(cooldown)
        }
        
        return response
    }
    
    // MARK: - Get Stats
    func getStats() async throws -> RouletteStats {
        return try await makeRequest(
            endpoint: "/roulette/stats",
            method: "GET"
        )
    }
    
    // MARK: - Reset Swipes
    func resetSwipes() async throws -> Bool {
        struct ResetResponse: Codable {
            let success: Bool
            let message: String
        }
        
        let response: ResetResponse = try await makeRequest(
            endpoint: "/roulette/reset",
            method: "POST"
        )
        return response.success
    }
    
    // MARK: - Get Preference Insights
    func getPreferenceInsights() async throws -> PreferenceInsights? {
        do {
            // L'API retourne directement PreferenceInsights, pas un wrapper
            let insights: PreferenceInsights = try await makeRequest(
                endpoint: "/roulette/preferences/insights",
                method: "GET"
            )
            return insights
        } catch let error as APIError {
            if case .httpError(let code) = error, code == 404 {
                return nil // Not enough data
            }
            throw error
        }
    }
    
    // MARK: - Analyze Preferences
    func analyzePreferences() async throws -> PreferenceInsights {
        let response: AnalyzePreferencesResponse = try await makeRequest(
            endpoint: "/roulette/preferences/analyze",
            method: "POST"
        )
        return response.insights
    }

    // MARK: - Daily Limit Management
    func getDailyLimitStatus() async throws -> DailyLimitStatus {
        return try await makeRequest(
            endpoint: "/roulette/daily-limit/status",
            method: "GET"
        )
    }
    
    func getCooldownInfo() async throws -> RouletteCooldown? {
        do {
            let cooldown: RouletteCooldown = try await makeRequest(
                endpoint: "/roulette/cooldown-info",
                method: "GET"
            )
            return cooldown
        } catch APIError.httpError(404) {
            // Pas en cooldown
            return nil
        } catch {
            throw error
        }
    }

    func claimDailyBonus() async throws -> ClaimDailyBonusResponse {
        return try await makeRequest(
            endpoint: "/roulette/daily-limit/claim-bonus",
            method: "POST"
        )
    }

    func getWeeklyStats() async throws -> WeeklyStatsResponse {
        return try await makeRequest(
            endpoint: "/roulette/daily-limit/weekly-stats",
            method: "GET"
        )
    }
}

