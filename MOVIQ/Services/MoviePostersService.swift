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
