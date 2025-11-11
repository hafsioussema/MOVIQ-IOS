//
//  CompleteUserProfile.swift
//  MOVIQ
//  Created on November 10, 2025.

import Foundation

// MARK: - Complete User Profile Model
struct CompleteUserProfile: Codable {
    let dateOfBirth: String
    let gender: String
    let bio: String?
    let country: String?
    let preferredLanguages: [String]
    let favoriteGenres: [String]
    let watchFrequency: String?
    
    enum CodingKeys: String, CodingKey {
        case dateOfBirth
        case gender
        case bio
        case country
        case preferredLanguages
        case favoriteGenres
        case watchFrequency
    }
    
    // Custom encoding to ensure all fields are ALWAYS sent
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        // These MUST be encoded even if empty
        try container.encode(dateOfBirth, forKey: .dateOfBirth)
        try container.encode(gender, forKey: .gender)
        try container.encode(preferredLanguages, forKey: .preferredLanguages)  // Always encode
        try container.encode(favoriteGenres, forKey: .favoriteGenres)          // Always encode
        
        // These are optional
        try container.encodeIfPresent(bio, forKey: .bio)
        try container.encodeIfPresent(country, forKey: .country)
        try container.encodeIfPresent(watchFrequency, forKey: .watchFrequency)
        
        print("🔍 CompleteUserProfile encoding:")
        print("   - preferredLanguages: \(preferredLanguages)")
        print("   - favoriteGenres: \(favoriteGenres)")
    }
}
