//
//  MovieGenre.swift
//  MOVIQ
//
//  Created on November 10, 2025.
//  Shared Movie Genre enum used across the app

import Foundation

enum MovieGenre: String, CaseIterable, Hashable, Codable {
    case action = "Action"
    case comedy = "Comedy"
    case drama = "Drama"
    case horror = "Horror"
    case romance = "Romance"
    case sciFi = "Sci-Fi"
    case thriller = "Thriller"
    case animation = "Animation"
    case documentary = "Documentary"
    case adventure = "Adventure"
    case mystery = "Mystery"
    case fantasy = "Fantasy"
    case crime = "Crime"
    case war = "War"
    case western = "Western"
    case musical = "Musical"
    case family = "Family"
    
    var icon: String {
        switch self {
        case .action: return "bolt.fill"
        case .comedy: return "face.smiling"
        case .drama: return "heart.fill"
<<<<<<< HEAD
        case .horror: return "skull.fill"
=======
        case .horror: return "eye.fill"
>>>>>>> origin/main
        case .romance: return "heart.circle.fill"
        case .sciFi: return "moon.stars.fill"
        case .thriller: return "exclamationmark.triangle.fill"
        case .animation: return "sparkles"
        case .documentary: return "film.fill"
        case .adventure: return "map.fill"
        case .mystery: return "questionmark.circle.fill"
        case .fantasy: return "wand.and.stars"
        case .crime: return "magnifyingglass"
        case .war: return "flag.fill"
        case .western: return "horseshoe.fill"
        case .musical: return "music.note"
        case .family: return "house.fill"
        }
    }
}
