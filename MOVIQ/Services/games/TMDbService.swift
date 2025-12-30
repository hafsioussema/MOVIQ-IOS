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
    
    // Cache to avoid calling API multiple times (Only used for generic popular requests)
    private var cachedMovies: [TMDbMovie]? = nil
    
    private init() {}
    
    
    // MARK: - Fetch Movies (Supports Filtering)
    
    func fetchMovies(page: Int = 1, genreId: Int? = nil, companyId: Int? = nil) async throws -> [TMDbMovie] {
        
        // If no filters are applied and page is 1, use cache
        if page == 1 && genreId == nil && companyId == nil, let cached = cachedMovies {
            return cached
        }
        
        guard var components = URLComponents(string: "\(baseURL)/discover/movie") else {
            throw URLError(.badURL)
        }
        
        var queryItems = [
            URLQueryItem(name: "api_key", value: apiKey),
            URLQueryItem(name: "sort_by", value: "popularity.desc"),
            URLQueryItem(name: "include_adult", value: "false"),
            URLQueryItem(name: "language", value: "en-US"),
            URLQueryItem(name: "page", value: "\(page)")
        ]
        
        if let gId = genreId {
            queryItems.append(URLQueryItem(name: "with_genres", value: "\(gId)"))
        }
        
        if let cId = companyId {
            queryItems.append(URLQueryItem(name: "with_companies", value: "\(cId)"))
        }
        
        components.queryItems = queryItems
        
        guard let url = components.url else { throw URLError(.badURL) }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let decoded = try JSONDecoder().decode(TMDbMovieResponse.self, from: data)
        
        // Filter movies with valid images
        let usable = decoded.results.filter {
            $0.backdropPath != nil || $0.posterPath != nil
        }
        
        // Update cache only if generic request
        if page == 1 && genreId == nil && companyId == nil {
            cachedMovies = usable
        }
        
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
    
    func generateVisualQuizQuestion(excluding usedIDs: Set<Int>, genreId: Int? = nil, companyId: Int? = nil) async throws -> VisualQuizQuestion {
        
        // Fetch from a random page (1-5) to variety
        let randomPage = Int.random(in: 1...3)
        let movies = try await fetchMovies(page: randomPage, genreId: genreId, companyId: companyId)
        
        // Filter unused movies with valid images
        let candidates = movies.filter {
            (imageURL(for: $0) != nil) && !usedIDs.contains($0.id)
        }
        
        guard candidates.count >= 4 else {
            // Need more data? Try page 1 if we tried random
            if randomPage != 1 {
                 let fallbackMovies = try await fetchMovies(page: 1, genreId: genreId, companyId: companyId)
                 let fallbackCandidates = fallbackMovies.filter { (imageURL(for: $0) != nil) && !usedIDs.contains($0.id) }
                 
                 if fallbackCandidates.count >= 4 {
                     return try buildQuestion(from: fallbackCandidates)
                 }
            }
            
            throw NSError(
                domain: "TMDB",
                code: 0,
                userInfo: [NSLocalizedDescriptionKey : "Not enough movies for a new question"]
            )
        }
        
        return try buildQuestion(from: candidates)
    }
    
    private func buildQuestion(from candidates: [TMDbMovie]) throws -> VisualQuizQuestion {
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
