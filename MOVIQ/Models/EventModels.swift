import Foundation

// MARK: - Event Status
enum EventStatus: String, Codable {
    case upcoming = "À venir"
    case ongoing = "En cours"
    case finished = "Terminé"
}

// MARK: - Event Type
enum EventType: String, Codable {
    case oscars = "Oscars"
    case goldenGlobes = "Golden Globes"
    case cesar = "César"
    case cannes = "Festival de Cannes"
    case venice = "Mostra de Venise"
    case berlin = "Berlinale"
}

// MARK: - Category Type
enum CategoryType: String, Codable {
    case bestFilm = "Meilleur Film"
    case bestActor = "Meilleur Acteur"
    case bestActress = "Meilleure Actrice"
    case bestDirector = "Meilleur Réalisateur"
    case bestSupportingActor = "Meilleur Acteur dans un Second Rôle"
    case bestSupportingActress = "Meilleure Actrice dans un Second Rôle"
    case bestScreenplay = "Meilleur Scénario"
    case bestCinematography = "Meilleure Photographie"
    case bestMusic = "Meilleure Musique"
    case bestEditing = "Meilleur Montage"
    case other = "Autre"
}

// MARK: - Event
struct Event: Codable, Identifiable {
    let id: String
    let type: EventType
    let name: String
    let edition: Int
    let description: String
    let history: String?
    let officialLink: String?
    let startDate: String
    let endDate: String
    let status: EventStatus?
    let logoUrl: String?
    let bannerUrl: String?
    let totalParticipants: Int
    let totalPredictions: Int
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case type
        case name
        case edition
        case description
        case history
        case officialLink
        case startDate
        case endDate
        case status
        case logoUrl
        case bannerUrl
        case totalParticipants
        case totalPredictions
    }
}

// MARK: - Award Category
struct AwardCategory: Codable, Identifiable {
    let id: String
    let eventId: String
    let type: CategoryType
    let name: String
    let description: String?
    let pointsValue: Int
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case eventId
        case type
        case name
        case description
        case pointsValue
    }
}

// MARK: - Event Movie Data
struct EventMovieData: Codable {
    let id: String
    let title: String
    let posterUrl: String?
    let tmdbId: Int?
}

// MARK: - Award Nomination
struct AwardNomination: Codable, Identifiable {
    let id: String
    let eventId: String
    let categoryId: String
    let nomineeName: String
    let movieId: String?
    let movieData: EventMovieData?
    let isWinner: Bool
    let predictionCount: Int
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case eventId
        case categoryId
        case nomineeName
        case movieId
        case movieData
        case isWinner
        case predictionCount
    }
}

// MARK: - Category With Nominations
struct CategoryWithNominations: Codable, Identifiable {
    var id: String { category.id }
    let category: AwardCategory
    let nominations: [AwardNomination]
}

// MARK: - Event Details
struct EventDetails: Codable {
    let event: Event
    let categories: [CategoryWithNominations]
    let totalCategories: Int
    let totalNominations: Int
}

// MARK: - Prediction
struct Prediction: Codable, Identifiable {
    // Use categoryId + nominationId as unique identifier
    var id: String { "\(categoryId)-\(nominationId)" }
    let categoryId: String
    let categoryName: String
    let nominationId: String
    let nomineeName: String?
    let predictedAt: String
    let isCorrect: Bool?
    let pointsEarned: Int
}

// MARK: - User Predictions
struct UserPredictions: Codable {
    let predictions: [Prediction]
    let totalPoints: Int
    let correctPredictions: Int
    let totalPredictions: Int
    let rank: Int
}

// MARK: - User Event Participation
struct UserEventParticipation: Codable, Identifiable {
    let id: String?
    let userId: String
    let eventId: String
    let totalPoints: Int
    let correctPredictions: Int
    let totalPredictions: Int
    let rank: Int
    let earnedBadges: [String]
    let joinedAt: String?
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case userId
        case eventId
        case totalPoints
        case correctPredictions
        case totalPredictions
        case rank
        case earnedBadges
        case joinedAt
    }
}

// MARK: - Leaderboard Entry User
struct LeaderboardUser: Codable {
    let id: String?
    let username: String?
    let email: String?
    let profilePicture: String?
}

// MARK: - Leaderboard Entry
struct LeaderboardEntry: Codable, Identifiable {
    // Use rank as unique identifier (should be unique per event)
    var id: String { "\(rank)" }
    let userId: LeaderboardUser?
    let totalPoints: Int
    let correctPredictions: Int
    let totalPredictions: Int
    let rank: Int
    let earnedBadges: [String]
    
    enum CodingKeys: String, CodingKey {
        case userId
        case totalPoints
        case correctPredictions
        case totalPredictions
        case rank
        case earnedBadges
    }
}

// MARK: - Make Prediction Request
struct MakePredictionRequest: Codable {
    let eventId: String
    let categoryId: String
    let nominationId: String
}

