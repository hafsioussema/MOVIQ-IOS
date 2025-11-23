//
//  TMDbService.swift
//  MOVIQ
//
//  Updated by ChatGPT
//

import Foundation

final class TMDbService {
    
    static let shared = TMDbService()
    
    private let apiKey = "1e37cfc820cd3fd1100e13bcb642f3a0"
    private let baseURL = "https://api.themoviedb.org/3"
    private let imageBaseURL = "https://image.tmdb.org/t/p/w500"
    
    // Cache to avoid calling API multiple times
    private var cachedMovies: [TMDbMovie]? = nil
    
    private init() {}
    
    
    // MARK: - Fetch Popular Movies (FAST MODE + CACHING)
    
    func fetchPopularMovies() async throws -> [TMDbMovie] {
        
        // ⚡ Return cached movies instantly
        if let cached = cachedMovies {
            return cached
        }
        
        guard var components = URLComponents(string: "\(baseURL)/discover/movie") else {
            throw URLError(.badURL)
        }
        
        // One page only → faster
        components.queryItems = [
            URLQueryItem(name: "api_key", value: apiKey),
            URLQueryItem(name: "sort_by", value: "popularity.desc"),
            URLQueryItem(name: "include_adult", value: "false"),
            URLQueryItem(name: "language", value: "en-US"),
            URLQueryItem(name: "page", value: "1")
        ]
        
        guard let url = components.url else { throw URLError(.badURL) }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let decoded = try JSONDecoder().decode(TMDbMovieResponse.self, from: data)
        
        // Filter movies with valid images
        let usable = decoded.results.filter {
            $0.backdropPath != nil || $0.posterPath != nil
        }
        
        // Cache them for later use
        cachedMovies = usable
        
        return usable
    }
    
    
    // MARK: - Build Image URL
    
    func imageURL(for movie: TMDbMovie) -> URL? {
        if let backdropPath = movie.backdropPath {
            return URL(string: imageBaseURL + backdropPath)
        }
        if let posterPath = movie.posterPath {
            return URL(string: imageBaseURL + posterPath)
        }
        return nil
    }
    
    
    // MARK: - Generate Quiz Question (Avoid repetition)
    
    func generateVisualQuizQuestion(excluding usedIDs: Set<Int>) async throws -> VisualQuizQuestion {
        
        let movies = try await fetchPopularMovies()
        
        // Filter unused movies with valid images
        let candidates = movies.filter {
            (imageURL(for: $0) != nil) && !usedIDs.contains($0.id)
        }
        
        guard candidates.count >= 4 else {
            throw NSError(
                domain: "TMDB",
                code: 0,
                userInfo: [NSLocalizedDescriptionKey : "Not enough movies for a new question"]
            )
        }
        
        // Pick 4 random options
        let selection = Array(candidates.shuffled().prefix(4))
        
        guard let correctMovie = selection.randomElement(),
              let url = imageURL(for: correctMovie) else {
            throw NSError(
                domain: "TMDB",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey : "Failed generating question"]
            )
        }
        
        return VisualQuizQuestion(
            imageURL: url,
            correctTitle: correctMovie.title,
            options: selection.map { $0.title }.shuffled(),
            correctMovieID: correctMovie.id
        )
    }
}
