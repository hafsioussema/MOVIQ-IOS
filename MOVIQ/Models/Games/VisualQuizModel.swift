//
//  VisualQuizModel.swift
//  MOVIQ
//
//  Created by Mac Mini 5 on 11/19/25.
//

import Foundation

// MARK: - TMDB Movie Models

struct TMDbMovie: Decodable, Identifiable {
    let id: Int
    let title: String
    let backdropPath: String?
    let posterPath: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case backdropPath = "backdrop_path"
        case posterPath = "poster_path"
    }
}

struct TMDbMovieResponse: Decodable {
    let results: [TMDbMovie]
}


// MARK: - Visual Quiz Question Model

struct VisualQuizQuestion {
    let imageURL: URL
    let correctTitle: String
    let options: [String]
    let correctMovieID: Int
    }
