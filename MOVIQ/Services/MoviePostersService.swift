//
//  MoviePostersService.swift
//  MOVIQ
//
//  Created on November 10, 2025.
//  Service to fetch movie posters for backgrounds
//

import Foundation

/// Service pour récupérer les affiches de films populaires
class MoviePostersService {
    static let shared = MoviePostersService()
    
    /// Clé API TMDB (à remplacer par votre vraie clé)
    private let tmdbAPIKey = "YOUR_TMDB_API_KEY_HERE"
    private let tmdbBaseURL = "https://api.themoviedb.org/3"
    private let tmdbImageBaseURL = "https://image.tmdb.org/t/p/w500"
    
    private init() {}
    
    /// URLs d'affiches de films populaires (The Movie Database - TMDB)
    /// Note: Ces URLs sont des exemples. Dans une vraie app, vous feriez un appel API à TMDB
    let popularMoviePosters: [String] = [
        // 2023-2024 Blockbusters
        "https://image.tmdb.org/t/p/w500/8cdWjvZQUExUUTzyp4t6EDMubfO.jpg", // Oppenheimer
        "https://image.tmdb.org/t/p/w500/qNBAXBIQlnOThrVvA6mA2B5ggV6.jpg", // Dune 2
        "https://image.tmdb.org/t/p/w500/nGxUxi3PfXDRm7Vg95VBNgNM8yc.jpg", // Barbie
        "https://image.tmdb.org/t/p/w500/xvzwzD32d1c67pxR6c7QKbfUKQA.jpg", // Killers of the Flower Moon
        
        // Classiques Cultes
        "https://image.tmdb.org/t/p/w500/r2J02Z2OpNTctfOSN1Ydgii51I3.jpg", // Interstellar
        "https://image.tmdb.org/t/p/w500/9Gtg2DzBhmYamXBS1hKAhiwbBKS.jpg", // Inception
        "https://image.tmdb.org/t/p/w500/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg", // Fight Club
        "https://image.tmdb.org/t/p/w500/3bhkrj58Vtu7enYsRolD1fZdja1.jpg", // The Godfather
        
        // Films Acclamés
        "https://image.tmdb.org/t/p/w500/q6y0Go1tsGEsmtFryDOJo3dEmqu.jpg", // The Shawshank Redemption
        "https://image.tmdb.org/t/p/w500/rCzpDGLbOoPwLjy3OAm5NUPOTrC.jpg", // The Dark Knight
        "https://image.tmdb.org/t/p/w500/qJ2tW6WMUDux911r6m7haRef0WH.jpg", // Pulp Fiction
        "https://image.tmdb.org/t/p/w500/ym1dxyOk4jFcSl4Q2zmRrA5BEEN.jpg", // Parasite
        
        // Sci-Fi & Fantasy
        "https://image.tmdb.org/t/p/w500/xBHvZcjRiWyobQ9kxBhO6B2dtRI.jpg", // Avatar
        "https://image.tmdb.org/t/p/w500/6oom5QYQ2yQTMJIbnvbkBL9cHo6.jpg", // The Lord of the Rings
        "https://image.tmdb.org/t/p/w500/udDclJoHjfjb8Ekgsd4FDteOkCU.jpg", // Blade Runner 2049
        "https://image.tmdb.org/t/p/w500/7IiTTgloJzvGI1TAYymCfbfl3vT.jpg", // The Matrix
        
        // Action & Thriller
        "https://image.tmdb.org/t/p/w500/4m1Au3YkjqsxF8iwQy0fPYSxE0h.jpg", // John Wick
        "https://image.tmdb.org/t/p/w500/qAZ0pzat24kLdO3o8ejmbLxyOac.jpg", // Mad Max: Fury Road
        "https://image.tmdb.org/t/p/w500/nMKdUUepR0i5zn0y1T4CsSB5chy.jpg", // Joker
        "https://image.tmdb.org/t/p/w500/lOSdUkGQmbAl5JQ3QoHqBZUbZhC.jpg", // Se7en
        
        // Animation
        "https://image.tmdb.org/t/p/w500/vpnVM9B6NMmQpWeZvzLvDESb2QY.jpg", // Spider-Man: Across the Spider-Verse
        "https://image.tmdb.org/t/p/w500/8Vt6mWEReuy4Of61Lnj5Xj704m8.jpg", // Spirited Away
        "https://image.tmdb.org/t/p/w500/q6SJBF1HVR2JSYkN7e4L8lMIDLm.jpg", // Toy Story
        "https://image.tmdb.org/t/p/w500/t5zCBSB5xMDKYjQZVhyIl4T1HN8.jpg", // Up
    ]
    
    /// Récupère un ensemble aléatoire d'affiches
    func getRandomPosters(count: Int = 12) -> [String] {
        return Array(popularMoviePosters.shuffled().prefix(count))
    }
    
    /// Divise les affiches en colonnes pour l'affichage
    func getPosterColumns(columnCount: Int = 3) -> [[String]] {
        let posters = getRandomPosters(count: columnCount * 4)
        return stride(from: 0, to: posters.count, by: 4).map {
            Array(posters[$0..<min($0 + 4, posters.count)])
        }
    }
}

// MARK: - TMDB API Integration (Optionnel - Pour de vraies données dynamiques)
extension MoviePostersService {
    
    /// Structure pour décoder la réponse TMDB
    struct TMDBResponse: Codable {
        let results: [Movie]
        
        struct Movie: Codable {
            let poster_path: String?
            let title: String
            let vote_average: Double
        }
    }
    
    /// Récupère les films populaires depuis TMDB (optionnel)
    func fetchPopularMovies() async throws -> [String] {
        guard tmdbAPIKey != "YOUR_TMDB_API_KEY_HERE" else {
            print("⚠️ TMDB API Key not configured, using static posters")
            return popularMoviePosters
        }
        
        let urlString = "\(tmdbBaseURL)/movie/popular?api_key=\(tmdbAPIKey)&language=en-US&page=1"
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(TMDBResponse.self, from: data)
        
        return response.results.compactMap { movie in
            guard let posterPath = movie.poster_path else { return nil }
            return "\(tmdbImageBaseURL)\(posterPath)"
        }
    }
}

// MARK: - Placeholder Poster Generator
extension MoviePostersService {
    
    /// Génère des couleurs pour les placeholders basées sur les genres
    static func getGenreColor(for index: Int) -> [String] {
        let genreColors: [[String]] = [
            ["#FF6B6B", "#C92A2A"], // Action - Rouge
            ["#4DABF7", "#1971C2"], // Sci-Fi - Bleu
            ["#51CF66", "#2B8A3E"], // Adventure - Vert
            ["#FF8787", "#C92A2A"], // Romance - Rose
            ["#845EF7", "#5F3DC4"], // Fantasy - Violet
            ["#FFD43B", "#E67700"], // Comedy - Jaune
            ["#868E96", "#495057"], // Drama - Gris
            ["#FF6B6B", "#C92A2A"], // Horror - Rouge foncé
        ]
        return genreColors[index % genreColors.count]
    }
}

// MARK: - RecommendationService
/// Independent service for all recommendation-related API calls
class RecommendationService {
    static let shared = RecommendationService()
    
<<<<<<< HEAD
    private let baseURL = "http://localhost:3000/api"
=======
    private let baseURL = "\(AppConfig.baseURL)/api"
>>>>>>> origin/main
    private let session = URLSession.shared
    
    private init() {}
    
    // MARK: - Get Quick Suggestion
    func getQuickSuggestion(mood: String?, availableTime: Int?) async throws -> QuickSuggestion {
        let request = RecommendationRequest(
            mood: mood,
            availableTime: availableTime,
            excludeGenres: nil,
            includeGenres: nil,
            limit: 1
        )
        
        guard let jsonData = try? JSONEncoder().encode(request) else {
            throw APIError.invalidURL
        }
        
        let response: QuickSuggestion = try await makeRequest(
            endpoint: "/recommendations/quick",
            method: "POST",
            body: jsonData
        )
        
        return response
    }
    
    // MARK: - Get Recommendations
    func getRecommendations(mood: String?, availableTime: Int?, limit: Int = 5) async throws -> [Movie] {
        let request = RecommendationRequest(
            mood: mood,
            availableTime: availableTime,
            excludeGenres: nil,
            includeGenres: nil,
            limit: limit
        )
        
        guard let jsonData = try? JSONEncoder().encode(request) else {
            throw APIError.invalidURL
        }
        
        let movies: [Movie] = try await makeRequest(
            endpoint: "/recommendations",
            method: "POST",
            body: jsonData
        )
        
        return movies
    }
    
<<<<<<< HEAD
=======
    // MARK: - Get AI Recommendations for Surprise Box (basées sur l'analyse IA de la roulette)
    func getAIRecommendations(limit: Int = 5) async throws -> [Movie] {
        // Utiliser l'endpoint spécifique de la roulette qui utilise l'analyse IA des swipes
        let movies: [Movie] = try await makeRequest(
            endpoint: "/roulette/recommendations?limit=\(limit)",
            method: "GET"
        )
        return movies
    }
    
>>>>>>> origin/main
    // MARK: - Submit Movie Feedback
    func submitMovieFeedback(movieId: String, feedback: String) async throws -> Bool {
        let feedbackData: [String: Any] = [
            "movieId": movieId,
            "feedback": feedback
        ]
        
        guard let jsonData = try? JSONSerialization.data(withJSONObject: feedbackData) else {
            throw APIError.invalidURL
        }
        
        struct FeedbackResponse: Decodable {
            let success: Bool
        }
        
        let response: FeedbackResponse = try await makeRequest(
            endpoint: "/recommendations/feedback",
            method: "POST",
            body: jsonData
        )
        
        return response.success
    }
    
    // MARK: - Get Viewing Statistics
    func getViewingStatistics() async throws -> ViewingStatistics {
        return try await makeRequest(
            endpoint: "/users/me/statistics",
            method: "GET"
        )
    }
    
    // MARK: - Get User Taste Profile
    func getUserTasteProfile() async throws -> UserTasteProfile {
        return try await makeRequest(
            endpoint: "/users/me/taste-profile",
            method: "GET"
        )
    }
    
    // MARK: - Update User Taste Profile
    func updateUserTasteProfile(_ profile: UserTasteProfile) async throws -> UserTasteProfile {
        guard let jsonData = try? JSONEncoder().encode(profile) else {
            throw APIError.invalidURL
        }
        
        return try await makeRequest(
            endpoint: "/users/me/taste-profile",
            method: "PUT",
            body: jsonData
        )
    }
    
    // MARK: - Get Trending Movies
    func getTrendingMovies(timeframe: String = "week", limit: Int = 10) async throws -> [Movie] {
        return try await makeRequest(
<<<<<<< HEAD
            endpoint: "/movies/trending?timeframe=\(timeframe)&limit=\(limit)",
=======
            endpoint: "/recommendations/movies/trending?timeframe=\(timeframe)&limit=\(limit)",
>>>>>>> origin/main
            method: "GET"
        )
    }
    
<<<<<<< HEAD
=======
    // MARK: - Get Upcoming Movies
    func getUpcomingMovies(limit: Int = 20) async throws -> [Movie] {
        return try await makeRequest(
            endpoint: "/recommendations/movies/upcoming?limit=\(limit)",
            method: "GET"
        )
    }
    
    // MARK: - Get Movies by Actor
    /// Get all movies (not just trending) where an actor has participated
    /// Pass limit: 0 or nil to get all movies without limit
    func getMoviesByActor(actorName: String, limit: Int? = nil) async throws -> [Movie] {
        guard let encodedActorName = actorName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
            throw APIError.invalidURL
        }
        // If limit is nil or 0, don't include limit parameter to get all movies
        let endpoint = if let limit = limit, limit > 0 {
            "/recommendations/movies/by-actor?actorName=\(encodedActorName)&limit=\(limit)"
        } else {
            "/recommendations/movies/by-actor?actorName=\(encodedActorName)&limit=0"
        }
        return try await makeRequest(
            endpoint: endpoint,
            method: "GET"
        )
    }
    
    // MARK: - Get Actor Details
    /// Get detailed information about an actor by TMDB ID
    func getActorDetails(actorId: Int) async throws -> ActorDetails {
        return try await makeRequest(
            endpoint: "/recommendations/actor/\(actorId)",
            method: "GET"
        )
    }
    
    // MARK: - Search Actor Details
    /// Search for an actor by name and return detailed information
    func searchActorDetails(actorName: String) async throws -> ActorDetails {
        guard let encodedActorName = actorName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
            throw APIError.invalidURL
        }
        return try await makeRequest(
            endpoint: "/recommendations/actor/search/\(encodedActorName)",
            method: "GET"
        )
    }
    
    // MARK: - Get Actor Rumors
    /// Get rumors/news for followed actors
    func getActorRumors(actorIds: [Int]) async throws -> [ActorRumor] {
        let idsParam = actorIds.map { String($0) }.joined(separator: ",")
        return try await makeRequest(
            endpoint: "/recommendations/actor/rumors?actorIds=\(idsParam)",
            method: "GET"
        )
    }
    
    // MARK: - Saved Rumors
    /// Save a rumor for the current user
    func saveRumor(_ rumor: ActorRumor) async throws -> Bool {
        guard let jsonData = try? JSONEncoder().encode(rumor) else {
            throw APIError.invalidURL
        }
        
        let _: ActorRumor = try await makeRequest(
            endpoint: "/recommendations/rumors/save",
            method: "POST",
            body: jsonData
        )
        return true
    }
    
    /// Remove a saved rumor for the current user
    func removeSavedRumor(rumorId: String) async throws -> Bool {
        struct DeleteResponse: Decodable {
            let message: String
        }
        let _: DeleteResponse = try await makeRequest(
            endpoint: "/recommendations/rumors/\(rumorId)",
            method: "DELETE"
        )
        return true
    }
    
    /// Get all saved rumors for the current user
    func getSavedRumors() async throws -> [ActorRumor] {
        return try await makeRequest(
            endpoint: "/recommendations/rumors/saved",
            method: "GET"
        )
    }
    
    /// Check if a rumor is saved by the current user
    func isRumorSaved(rumorId: String) async throws -> Bool {
        struct SavedResponse: Decodable {
            let saved: Bool
        }
        let response: SavedResponse = try await makeRequest(
            endpoint: "/recommendations/rumors/\(rumorId)/saved",
            method: "GET"
        )
        return response.saved
    }
    
>>>>>>> origin/main
    // MARK: - Get Top Genres
    func getTopGenres(limit: Int = 5) async throws -> [String: Int] {
        struct GenresResponse: Decodable {
            let genres: [String: Int]
        }
        
        let response: GenresResponse = try await makeRequest(
            endpoint: "/users/me/top-genres?limit=\(limit)",
            method: "GET"
        )
        
        return response.genres
    }
    
    // MARK: - Get Mood Distribution
    func getMoodDistribution() async throws -> [String: Int] {
        struct MoodResponse: Decodable {
            let moods: [String: Int]
        }
        
        let response: MoodResponse = try await makeRequest(
            endpoint: "/users/me/mood-distribution",
            method: "GET"
        )
        
        return response.moods
    }
    
    // MARK: - Submit Movie Review
    func submitMovieReview(_ review: MovieReview) async throws -> MovieReview {
        guard let jsonData = try? JSONEncoder().encode(review) else {
            throw APIError.invalidURL
        }
        
        return try await makeRequest(
            endpoint: "/reviews",
            method: "POST",
            body: jsonData
        )
    }
    
    // MARK: - Get Suggestion History
    func getSuggestionHistory(limit: Int = 10) async throws -> [QuickSuggestion] {
        struct HistoryItem: Decodable {
            let movie: Movie
            let reason: String
            let matchPercentage: Int
            let suggestedAt: String?
        }
        
        let historyItems: [HistoryItem] = try await makeRequest(
            endpoint: "/recommendations/quick/history?limit=\(limit)",
            method: "GET"
        )
        
        print("📥 Loaded \(historyItems.count) items from history")
        
        return historyItems.map { item in
            QuickSuggestion(
                movie: item.movie,
                reason: item.reason,
                matchPercentage: item.matchPercentage
            )
        }
    }
    
    // MARK: - Get Similar Movies
    func getSimilarMovies(movieId: String, limit: Int = 10) async throws -> [Movie] {
        let movies: [Movie] = try await makeRequest(
            endpoint: "/recommendations/similar/\(movieId)?limit=\(limit)",
            method: "GET"
        )
        
        print("📥 Loaded \(movies.count) similar movies")
        
        return movies
    }
    
    // MARK: - Get Movie Details with Cast
    func getMovieDetails(movieId: String) async throws -> Movie {
        let movie: Movie = try await makeRequest(
            endpoint: "/recommendations/details/\(movieId)",
            method: "GET"
        )
        
        print("📥 Loaded movie details with \(movie.cast?.count ?? 0) cast members")
        
        return movie
    }
    
<<<<<<< HEAD
=======
    // MARK: - Get Watch Providers
    func getWatchProviders(movieId: String) async throws -> WatchProvidersResponse {
        let response: WatchProvidersResponse = try await makeRequest(
            endpoint: "/recommendations/watch-providers/\(movieId)",
            method: "GET"
        )
        
        print("📺 Loaded watch providers: \(response.flatrate.count) streaming, \(response.rent.count) rent, \(response.buy.count) buy")
        
        return response
    }
    
>>>>>>> origin/main
    // MARK: - Watchlist Methods
    func createWatchlist(name: String, description: String? = nil) async throws -> Watchlist {
        let request = CreateWatchlistRequest(name: name, description: description)
        guard let jsonData = try? JSONEncoder().encode(request) else {
            throw APIError.invalidURL
        }
        
        let watchlist: Watchlist = try await makeRequest(
            endpoint: "/recommendations/watchlist",
            method: "POST",
            body: jsonData
        )
        
        return watchlist
    }
    
    func getUserWatchlists() async throws -> [Watchlist] {
        let watchlists: [Watchlist] = try await makeRequest(
            endpoint: "/recommendations/watchlist",
            method: "GET"
        )
        
        return watchlists
    }
    
    func getWatchlistById(watchlistId: String) async throws -> Watchlist {
        let watchlist: Watchlist = try await makeRequest(
            endpoint: "/recommendations/watchlist/\(watchlistId)",
            method: "GET"
        )
        
        return watchlist
    }
    
    func addMovieToWatchlist(movieId: String, watchlistId: String? = nil, watchlistName: String? = nil) async throws -> Watchlist {
        let request = AddToWatchlistRequest(movieId: movieId, watchlistId: watchlistId, watchlistName: watchlistName)
        guard let jsonData = try? JSONEncoder().encode(request) else {
            throw APIError.invalidURL
        }
        
        let watchlist: Watchlist = try await makeRequest(
            endpoint: "/recommendations/watchlist/add",
            method: "POST",
            body: jsonData
        )
        
        return watchlist
    }
    
    func removeMovieFromWatchlist(movieId: String, watchlistId: String) async throws -> Watchlist {
        let request = RemoveFromWatchlistRequest(movieId: movieId, watchlistId: watchlistId)
        guard let jsonData = try? JSONEncoder().encode(request) else {
            throw APIError.invalidURL
        }
        
        let watchlist: Watchlist = try await makeRequest(
            endpoint: "/recommendations/watchlist/remove",
            method: "POST",
            body: jsonData
        )
        
        return watchlist
    }
    
    func deleteWatchlist(watchlistId: String) async throws -> Bool {
        struct DeleteResponse: Decodable {
            let success: Bool
        }
        
        let response: DeleteResponse = try await makeRequest(
            endpoint: "/recommendations/watchlist/\(watchlistId)",
            method: "DELETE"
        )
        
        return response.success
    }
    
    // MARK: - Vision Analysis
    func analyzeImage(imageData: String, mimeType: String?, description: String?, analysisType: String = "ambiance") async throws -> VisionAnalysisResult {
        let request: [String: Any] = [
            "imageData": imageData,
            "mimeType": mimeType ?? "image/jpeg",
            "description": description ?? "",
            "analysisType": analysisType
        ]
        
        print("📤 iOS Service: Sending request with analysisType: \(analysisType)")
        if let jsonString = try? JSONSerialization.data(withJSONObject: request),
           let json = String(data: jsonString, encoding: .utf8) {
            print("📤 iOS Service: Request body keys: \(request.keys.joined(separator: ", "))")
        }
        
        guard let jsonData = try? JSONSerialization.data(withJSONObject: request) else {
            throw APIError.invalidURL
        }
        
        let result: VisionAnalysisResult = try await makeRequest(
            endpoint: "/vision/analyze",
            method: "POST",
            body: jsonData
        )
        
        print("📸 Image analyzed successfully - Type: \(analysisType), Mood: \(result.mood), Confidence: \(result.confidence)%, Detected: \(result.detectedElements)")
        
        return result
    }
    
    // MARK: - Get Analysis History
    func getAnalysisHistory(limit: Int = 10) async throws -> [VisionAnalysisHistory] {
        let history: [VisionAnalysisHistory] = try await makeRequest(
            endpoint: "/vision/history?limit=\(limit)",
            method: "GET"
        )
        
        print("📥 Loaded \(history.count) analysis items from history")
        
        return history
    }
    
    // MARK: - Delete Analysis
    func deleteAnalysis(_ analysisId: String) async throws -> Bool {
        struct DeleteResponse: Decodable {
            let success: Bool
        }
        
        let response: DeleteResponse = try await makeRequest(
            endpoint: "/vision/history/\(analysisId)",
            method: "DELETE"
        )
        
        return response.success
    }
    
<<<<<<< HEAD
=======
    // MARK: - Advanced Search
    func advancedSearch(request: AdvancedSearchRequest) async throws -> AdvancedSearchResponse {
        guard let jsonData = try? JSONEncoder().encode(request) else {
            throw APIError.invalidURL
        }
        
        let response: AdvancedSearchResponse = try await makeRequest(
            endpoint: "/recommendations/search/advanced",
            method: "POST",
            body: jsonData
        )
        
        return response
    }
    
    // MARK: - Search Suggestions
    func getSearchSuggestions(query: String, limit: Int = 10) async throws -> [SearchSuggestion] {
        guard query.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2 else {
            return []
        }
        
        guard let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
            throw APIError.invalidURL
        }
        
        let suggestions: [SearchSuggestion] = try await makeRequest(
            endpoint: "/recommendations/search/suggestions?query=\(encodedQuery)&limit=\(limit)",
            method: "GET"
        )
        
        return suggestions
    }
    
    // MARK: - Search Person (Actors/Directors)
    func searchPerson(query: String, limit: Int = 10) async throws -> [PersonSuggestion] {
        guard query.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2 else {
            return []
        }
        
        guard let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
            throw APIError.invalidURL
        }
        
        let suggestions: [PersonSuggestion] = try await makeRequest(
            endpoint: "/recommendations/search/person?query=\(encodedQuery)&limit=\(limit)",
            method: "GET"
        )
        
        return suggestions
    }
    
>>>>>>> origin/main
    // MARK: - Private Helper Methods
    private func makeRequest<T: Decodable>(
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
        
        // Add authorization token if available
        if let token = AuthService.shared.getToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        if let body = body {
            request.httpBody = body
        }
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.networkError(NSError(domain: "", code: -1))
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.httpError(httpResponse.statusCode)
        }
        
        let decoder = JSONDecoder()
        // Handle multiple date formats
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let dateString = try container.decode(String.self)
            
            // Try ISO8601 format first
            if let date = ISO8601DateFormatter().date(from: dateString) {
                return date
            }
            
            // Try other common formats
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            
            for format in ["yyyy-MM-dd'T'HH:mm:ss.SSSZ", "yyyy-MM-dd'T'HH:mm:ssZ", "yyyy-MM-dd HH:mm:ss"] {
                formatter.dateFormat = format
                if let date = formatter.date(from: dateString) {
                    return date
                }
            }
            
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Cannot decode date: \(dateString)")
        }
        
        do {
            if data.isEmpty || String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespaces).isEmpty == true {
                let emptyData = "{}".data(using: .utf8) ?? data
                return try decoder.decode(T.self, from: emptyData)
            }
            
            let rawJSON = String(data: data, encoding: .utf8) ?? "Unable to parse"
            print("📦 Raw JSON Response: \(rawJSON)")
            
            return try decoder.decode(T.self, from: data)
        } catch DecodingError.keyNotFound(let key, let context) {
            print("❌ Key '\(key)' not found: \(context.debugDescription)")
            print("📦 Raw data: \(String(data: data, encoding: .utf8) ?? "Unable to parse")")
            throw APIError.decodingError
        } catch DecodingError.typeMismatch(let type, let context) {
            print("❌ Type mismatch for \(type): \(context.debugDescription)")
            print("📦 Raw data: \(String(data: data, encoding: .utf8) ?? "Unable to parse")")
            throw APIError.decodingError
        } catch {
            print("❌ Decoding Error: \(error)")
            print("📦 Raw data: \(String(data: data, encoding: .utf8) ?? "Unable to parse")")
            throw APIError.decodingError
        }
    }
}
