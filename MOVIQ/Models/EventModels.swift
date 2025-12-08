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
    case other = "Autre"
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
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        edition = try container.decode(Int.self, forKey: .edition)
        description = try container.decode(String.self, forKey: .description)
        history = try container.decodeIfPresent(String.self, forKey: .history)
        officialLink = try container.decodeIfPresent(String.self, forKey: .officialLink)
        startDate = try container.decode(String.self, forKey: .startDate)
        endDate = try container.decode(String.self, forKey: .endDate)
        logoUrl = try container.decodeIfPresent(String.self, forKey: .logoUrl)
        bannerUrl = try container.decodeIfPresent(String.self, forKey: .bannerUrl)
        totalParticipants = try container.decode(Int.self, forKey: .totalParticipants)
        totalPredictions = try container.decode(Int.self, forKey: .totalPredictions)
        
        // Robust Enum Decoding
        if let typeString = try? container.decode(String.self, forKey: .type),
           let eventType = EventType(rawValue: typeString) {
            type = eventType
        } else {
            type = .other // Default fallback
        }
        
        if let statusString = try? container.decode(String.self, forKey: .status),
           let eventStatus = EventStatus(rawValue: statusString) {
            status = eventStatus
        } else {
            status = nil
        }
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
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        eventId = try container.decode(String.self, forKey: .eventId)
        name = try container.decode(String.self, forKey: .name)
        description = try container.decodeIfPresent(String.self, forKey: .description)
        pointsValue = try container.decode(Int.self, forKey: .pointsValue)
        
        // Robust decoding for type
        if let typeString = try? container.decode(String.self, forKey: .type),
           let categoryType = CategoryType(rawValue: typeString) {
            type = categoryType
        } else {
            type = .other
        }
    }
}

// MARK: - Event Movie Data

struct EventMovieData: Codable {
    let id: String
    let title: String
    let posterUrl: String?
    let tmdbId: Int?
    
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case posterUrl
        case tmdbId
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        // Handle id being string or int
        if let idString = try? container.decode(String.self, forKey: .id) {
            id = idString
        } else if let idInt = try? container.decode(Int.self, forKey: .id) {
            id = String(idInt)
        } else {
            id = UUID().uuidString
        }
        
        // Fallback for title if missing (shouldn't happen given it's required in TS, but safe)
        title = (try? container.decode(String.self, forKey: .title)) ?? "Unknown Title"
        
        posterUrl = try container.decodeIfPresent(String.self, forKey: .posterUrl)
        
        // Handle tmdbId being int or string
        if let tmdbInt = try? container.decode(Int.self, forKey: .tmdbId) {
            tmdbId = tmdbInt
        } else if let tmdbString = try? container.decode(String.self, forKey: .tmdbId) {
            tmdbId = Int(tmdbString)
        } else {
            tmdbId = nil
        }
    }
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
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        id = try container.decode(String.self, forKey: .id)
        eventId = try container.decode(String.self, forKey: .eventId)
        categoryId = try container.decode(String.self, forKey: .categoryId)
        nomineeName = try container.decode(String.self, forKey: .nomineeName)
        
        // Robust optional decoding
        movieId = try container.decodeIfPresent(String.self, forKey: .movieId)
        // Extract movieData safely; if it fails, just set nil
        movieData = try? container.decodeIfPresent(EventMovieData.self, forKey: .movieData)
        
        // Handle boolean or string for isWinner (just in case)
        if let isWinnerBool = try? container.decode(Bool.self, forKey: .isWinner) {
            isWinner = isWinnerBool
        } else {
            isWinner = false
        }
        
        // Handle string or int for predictionCount
        if let count = try? container.decode(Int.self, forKey: .predictionCount) {
            predictionCount = count
        } else if let countString = try? container.decode(String.self, forKey: .predictionCount),
                  let count = Int(countString) {
            predictionCount = count
        } else {
            predictionCount = 0
        }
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
    
    enum CodingKeys: String, CodingKey {
        case predictions
        case totalPoints
        case correctPredictions
        case totalPredictions
        case rank
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        predictions = try container.decode([Prediction].self, forKey: .predictions)
        totalPoints = try container.decode(Int.self, forKey: .totalPoints)
        correctPredictions = try container.decode(Int.self, forKey: .correctPredictions)
        // Default missing fields to 0
        totalPredictions = try container.decodeIfPresent(Int.self, forKey: .totalPredictions) ?? 0
        rank = try container.decodeIfPresent(Int.self, forKey: .rank) ?? 0
    }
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

// MARK: - Event Extension for Date-Based Status
extension Event {
    /// Parse une date string dans différents formats possibles
    private func parseDate(_ dateString: String) -> Date? {
        // Format ISO8601 complet (avec heure)
        let iso8601Formatter = ISO8601DateFormatter()
        if let date = iso8601Formatter.date(from: dateString) {
            return date
        }
        
        // Format date uniquement (YYYY-MM-DD)
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        dateFormatter.timeZone = TimeZone(identifier: "UTC")
        if let date = dateFormatter.date(from: dateString) {
            return date
        }
        
        // Format avec T00:00:00.000Z
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
        if let date = dateFormatter.date(from: dateString) {
            return date
        }
        
        // Format avec T00:00:00Z
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss'Z'"
        if let date = dateFormatter.date(from: dateString) {
            return date
        }
        
        return nil
    }
    
    /// Calcule le statut réel de l'événement basé sur les dates
    var calculatedStatus: EventStatus {
        guard let start = parseDate(startDate),
              let end = parseDate(endDate) else {
            // Si impossible de parser les dates, retourner le statut de l'API
            print("⚠️ Unable to parse dates for event: \(name)")
            print("   startDate: \(startDate)")
            print("   endDate: \(endDate)")
            return status ?? .upcoming
        }
        
        let now = Date()
        
        // Pour déboguer
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        print("🔍 Event: \(name)")
        print("   Now: \(formatter.string(from: now))")
        print("   Start: \(formatter.string(from: start))")
        print("   End: \(formatter.string(from: end))")
        
        if now < start {
            print("   ➡️ Status: upcoming")
            return .upcoming
        } else if now > end {
            print("   ➡️ Status: finished")
            return .finished
        } else {
            print("   ➡️ Status: ongoing")
            return .ongoing
        }
    }
    
    /// Vérifie si l'événement correspond au statut spécifié (basé sur les dates)
    func matchesStatus(_ targetStatus: EventStatus) -> Bool {
        return calculatedStatus == targetStatus
    }
}

