import Foundation

// MARK: - Cast Member
struct CastMember: Codable, Identifiable {
    let id: Int
    let name: String
    let character: String
    let profilePath: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case character
        case profilePath
    }
    
    var profileUrl: String? {
        guard let profilePath = profilePath else { return nil }
        return "https://image.tmdb.org/t/p/w185\(profilePath)"
    }
    
    var initials: String {
        let components = name.split(separator: " ")
        if components.count >= 2 {
            return String(components[0].prefix(1)) + String(components[components.count - 1].prefix(1))
        } else {
            return String(name.prefix(2))
        }
    }
    
    var backgroundColor: String {
        let colors = ["FF6B6B", "4DABF7", "51CF66", "FFD43B", "845EF7", "FF8787", "74C0FC", "94D82D"]
        let hash = name.hashValue
        return colors[abs(hash) % colors.count]
    }
}

// MARK: - Movie Model
struct Movie: Codable, Identifiable {
    // Propriétés de base
    let id: String
    let title: String
    let synopsis: String?
    let genre: [String]
    let duration: Int? // en minutes (optionnel pour Vision API)
    let releaseDate: String?
    let posterUrl: String?
    let backdropUrl: String?
    let rating: Double
    let actors: [String]?
    let director: String?
    let tmdbId: Int?
    let trailerUrl: String?
    let cast: [CastMember]?
    
    // Propriétés supplémentaires pour la vue détaillée
    let originalLanguage: String?
    let budget: Int?
    let revenue: Int?
    let dominantColor: String?
    
    // Propriétés de recommandation
    let recommendationReason: String?
    let relevanceScore: Int?
    
    // Propriétés calculées
    var overview: String { synopsis ?? "No description available." }
    var genres: [String] { genre }
    
    // Initialiseur pour les prévisualisations
    init(
        id: String = UUID().uuidString,
        title: String,
        overview: String? = nil,
        genres: [String] = [],
        duration: Int? = 120,
        releaseDate: String? = nil,
        posterPath: String? = nil,
        backdropPath: String? = nil,
        rating: Double = 0.0,
        actors: [String]? = nil,
        director: String? = nil,
        tmdbId: Int? = nil,
        trailerUrl: String? = nil,
        cast: [CastMember]? = nil,
        budget: Int? = nil,
        revenue: Int? = nil,
        originalLanguage: String? = "en",
        dominantColor: String? = nil,
        recommendationReason: String? = nil,
        relevanceScore: Int? = nil
    ) {
        self.id = id
        self.title = title
        self.synopsis = overview
        self.genre = genres
        self.duration = duration
        self.releaseDate = releaseDate
        self.posterUrl = posterPath
        self.backdropUrl = backdropPath
        self.rating = rating
        self.actors = actors
        self.director = director
        self.tmdbId = tmdbId
        self.trailerUrl = trailerUrl
        self.cast = cast
        self.originalLanguage = originalLanguage
        self.budget = budget
        self.revenue = revenue
        self.dominantColor = dominantColor
        self.recommendationReason = recommendationReason
        self.relevanceScore = relevanceScore
    }
    
    // Pour la compatibilité avec le décodage
    enum CodingKeys: String, CodingKey {
        case id, title, synopsis, genre, duration, releaseDate, posterUrl, backdropUrl, rating, actors, director, tmdbId, trailerUrl, cast, originalLanguage, budget, revenue, dominantColor, recommendationReason, relevanceScore
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        synopsis = try container.decodeIfPresent(String.self, forKey: .synopsis)
        genre = try container.decodeIfPresent([String].self, forKey: .genre) ?? []
        duration = try container.decodeIfPresent(Int.self, forKey: .duration)
        releaseDate = try container.decodeIfPresent(String.self, forKey: .releaseDate)
        posterUrl = try container.decodeIfPresent(String.self, forKey: .posterUrl)
        backdropUrl = try container.decodeIfPresent(String.self, forKey: .backdropUrl)
        rating = try container.decode(Double.self, forKey: .rating)
        actors = try container.decodeIfPresent([String].self, forKey: .actors)
        director = try container.decodeIfPresent(String.self, forKey: .director)
        tmdbId = try container.decodeIfPresent(Int.self, forKey: .tmdbId)
        trailerUrl = try container.decodeIfPresent(String.self, forKey: .trailerUrl)
        cast = try container.decodeIfPresent([CastMember].self, forKey: .cast)
        originalLanguage = try container.decodeIfPresent(String.self, forKey: .originalLanguage)
        budget = try container.decodeIfPresent(Int.self, forKey: .budget)
        revenue = try container.decodeIfPresent(Int.self, forKey: .revenue)
        dominantColor = try container.decodeIfPresent(String.self, forKey: .dominantColor)
        recommendationReason = try container.decodeIfPresent(String.self, forKey: .recommendationReason)
        relevanceScore = try container.decodeIfPresent(Int.self, forKey: .relevanceScore)
    }
}

// MARK: - User Taste Profile
struct UserTasteProfile: Codable, Identifiable {
    let id: String
    let userId: String
    let preferredGenres: [String]
    let preferredActors: [String]
    let preferredAmbiance: [String] // ex: ["dark", "romantic", "action"]
    let dominantEmotion: [String] // ex: ["happy", "sad", "excited"]
    let watchingPreferences: WatchingPreferences
    let createdAt: String
    let updatedAt: String
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case userId
        case preferredGenres
        case preferredActors
        case preferredAmbiance
        case dominantEmotion
        case watchingPreferences
        case createdAt
        case updatedAt
    }
}

struct WatchingPreferences: Codable {
    let maxDuration: Int? // en minutes
    let watchingHours: [Int]? // ex: [19, 20, 21, 22] pour soirée
    let watchingDays: [String]? // ex: ["Friday", "Saturday"]
    let minRating: Double?
}

// MARK: - Recommendation Request
struct RecommendationRequest: Codable {
    let mood: String?
    let availableTime: Int?
    let excludeGenres: [String]?
    let includeGenres: [String]?
    let limit: Int
    
    init(mood: String? = nil, availableTime: Int? = nil, excludeGenres: [String]? = nil, includeGenres: [String]? = nil, limit: Int = 5) {
        self.mood = mood
        self.availableTime = availableTime
        self.excludeGenres = excludeGenres
        self.includeGenres = includeGenres
        self.limit = limit
    }
}

// MARK: - Recommendation Response
struct RecommendationResponse: Codable {
    let movies: [Movie]
    let reason: String
    let matchScore: Double // 0.0 to 1.0
}

// MARK: - Movie Review/Critique
struct MovieReview: Codable, Identifiable {
    let id: String
    let userId: String
    let movieId: String
    let rating: Double // 1-5
    let emotion: String // ex: "happy", "sad", "excited"
    let review: String
    let watchedAt: String
    let duration: Int // temps regardé en minutes
    let createdAt: String
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case userId
        case movieId
        case rating
        case emotion
        case review
        case watchedAt
        case duration
        case createdAt
    }
}

// MARK: - Watching History
struct WatchingHistory: Codable, Identifiable {
    let id: String
    let userId: String
    let movieId: String
    let movie: Movie?
    let startedAt: String
    let finishedAt: String?
    let watchedPercentage: Int // 0-100
    let createdAt: String
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case userId
        case movieId
        case movie
        case startedAt
        case finishedAt
        case watchedPercentage
        case createdAt
    }
}

// MARK: - Viewing Statistics
struct ViewingStatistics: Codable {
    let totalMoviesWatched: Int
    let totalHoursWatched: Double
    let favoriteGenre: String?
    let averageRating: Double
    let dominantMood: String?
    let mostWatchedActor: String?
    let streakDays: Int // jours consécutifs de visionnage
    let genreBreakdown: [String: Int] // genre -> nombre de films
    let moodTrend: [String: Int] // mood -> nombre de fois
    let monthlyWatchedMovies: [Int] // 12 derniers mois
}

// MARK: - Quick Discovery/Quick Suggestion
struct QuickSuggestion: Codable, Identifiable {
    let id: UUID
    let movie: Movie
    let reason: String
    let matchPercentage: Int
    
    // Initialiseur pour la création manuelle
    init(id: UUID = UUID(), movie: Movie, reason: String, matchPercentage: Int) {
        self.id = id
        self.movie = movie
        self.reason = reason
        self.matchPercentage = matchPercentage
    }
    
    // Pour la compatibilité avec le décodage
    enum CodingKeys: String, CodingKey {
        case id, movie, reason, matchPercentage
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? container.decodeIfPresent(UUID.self, forKey: .id)) ?? UUID()
        movie = try container.decode(Movie.self, forKey: .movie)
        reason = try container.decode(String.self, forKey: .reason)
        matchPercentage = try container.decode(Int.self, forKey: .matchPercentage)
    }
}

// MARK: - Chat Message for Chatbot
struct ChatMessage: Identifiable {
    let id = UUID()
    let content: String
    let isFromUser: Bool
    let timestamp: Date
    var movieSuggestions: [Movie]? = nil
    var metadata: [String: Any]? = nil
}

// MARK: - Chatbot Request/Response
struct ChatbotRequest: Codable {
    let message: String
    let conversationId: String?
}

struct ChatbotResponse: Codable {
    let reply: String
    let movieSuggestions: [Movie]?
    let conversationId: String
    let action: ChatbotAction?
}

enum ChatbotAction: String, Codable {
    case showMovie
    case showGenre
    case showRecommendations
    case playTrailer
    case none
}

// MARK: - Visual Search/Image Analysis
struct ImageAnalysisRequest: Codable {
    let imageBase64: String
    let analysisType: String // "actor", "movie", "ambiance"
}

struct ImageAnalysisResponse: Codable {
    let detectedItems: [String]
    let suggestedMovies: [Movie]
    let confidence: Double // 0.0 to 1.0
    let ambiance: String?
}

// MARK: - Favorites List
struct FavoritesList: Codable, Identifiable {
    let id: String
    let userId: String
    let name: String
    let description: String?
    let movies: [String] // IDs des films
    let createdAt: String
    var isPublic: Bool = false
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case userId
        case name
        case description
        case movies
        case createdAt
        case isPublic
    }
}

// MARK: - Watchlist
struct Watchlist: Codable, Identifiable {
    let id: String
    let userId: String
    let name: String
    let description: String?
    let movies: [WatchlistMovie]
    let isDefault: Bool
    let createdAt: String?
    let updatedAt: String?
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case userId
        case name
        case description
        case movies
        case isDefault
        case createdAt
        case updatedAt
    }
}

struct WatchlistMovie: Codable, Identifiable {
    let movieId: String
    let addedAt: String
    let movie: Movie
    
    var id: String { movieId }
}

// MARK: - Watchlist DTOs
struct CreateWatchlistRequest: Codable {
    let name: String
    let description: String?
}

struct AddToWatchlistRequest: Codable {
    let movieId: String
    let watchlistId: String?
    let watchlistName: String?
}

struct RemoveFromWatchlistRequest: Codable {
    let movieId: String
    let watchlistId: String
}

// MARK: - Rotten Tomatoes Review
struct RottenTomatoesReview: Codable, Identifiable {
    let id: UUID = UUID()
    let criticName: String
    let criticSource: String
    let rating: String
    let reviewText: String
    let url: String?
    let date: String?
    let isFresh: Bool?
    
    enum CodingKeys: String, CodingKey {
        case criticName
        case criticSource
        case rating
        case reviewText
        case url
        case date
        case isFresh
    }
}

// MARK: - Advanced Search Models
enum SortBy: String, Codable {
    case popularity = "popularity"
    case rating = "rating"
    case releaseDate = "releaseDate"
    case title = "title"
    case duration = "duration"
}

enum SortOrder: String, Codable {
    case asc = "asc"
    case desc = "desc"
}

enum AvailabilityType: String, Codable {
    case streaming = "streaming"
    case rent = "rent"
    case buy = "buy"
    case free = "free"
}

struct AdvancedSearchRequest: Codable, Equatable {
    let query: String?
    let genres: [String]?
    let actors: [String]?
    let director: String?
    let yearFrom: Int?
    let yearTo: Int?
    let minRating: Double?
    let maxRating: Double?
    let minDuration: Int?
    let maxDuration: Int?
    let countries: [String]?
    let languages: [String]?
    let availability: String?
    let minRottenTomatoesScore: Int?
    let sortBy: String?
    let sortOrder: String?
    let page: Int?
    let limit: Int?
    
    init(
        query: String? = nil,
        genres: [String]? = nil,
        actors: [String]? = nil,
        director: String? = nil,
        yearFrom: Int? = nil,
        yearTo: Int? = nil,
        minRating: Double? = nil,
        maxRating: Double? = nil,
        minDuration: Int? = nil,
        maxDuration: Int? = nil,
        countries: [String]? = nil,
        languages: [String]? = nil,
        availability: String? = nil,
        minRottenTomatoesScore: Int? = nil,
        sortBy: String? = nil,
        sortOrder: String? = nil,
        page: Int? = nil,
        limit: Int? = nil
    ) {
        self.query = query
        self.genres = genres
        self.actors = actors
        self.director = director
        self.yearFrom = yearFrom
        self.yearTo = yearTo
        self.minRating = minRating
        self.maxRating = maxRating
        self.minDuration = minDuration
        self.maxDuration = maxDuration
        self.countries = countries
        self.languages = languages
        self.availability = availability
        self.minRottenTomatoesScore = minRottenTomatoesScore
        self.sortBy = sortBy
        self.sortOrder = sortOrder
        self.page = page
        self.limit = limit
    }
}

struct AdvancedSearchResponse: Codable {
    let movies: [Movie]
    let total: Int
    let page: Int
    let totalPages: Int
}

struct SearchSuggestion: Codable, Identifiable {
    let id: String
    let title: String
    let releaseDate: String?
    let posterUrl: String?
}

struct PersonSuggestion: Codable, Identifiable {
    let id: Int
    let name: String
    let knownFor: String? // "Acting" or "Directing"
    let profilePath: String?
    let popularity: Double
    
    var profileUrl: String? {
        guard let profilePath = profilePath else { return nil }
        return "https://image.tmdb.org/t/p/w185\(profilePath)"
    }
}

// MARK: - Rotten Tomatoes Data
struct RottenTomatoesData: Codable {
    let rottenTomatoesScore: Int
    let audienceScore: Int
    let reviews: [RottenTomatoesReview]
    let url: String
    let consensus: String?
    let totalReviewsCount: Int?
    
    enum CodingKeys: String, CodingKey {
        case rottenTomatoesScore
        case audienceScore
        case reviews
        case url
        case consensus
        case totalReviewsCount
    }
}

// MARK: - Watch Provider
struct WatchProvider: Codable, Identifiable {
    let id: Int
    let name: String
    let logoPath: String?
    let link: String?
    let displayPriority: Int?
    let price: String?
    let currency: String?
    let formattedPrice: String?
    
    enum CodingKeys: String, CodingKey {
        case id = "provider_id"
        case name = "provider_name"
        case logoPath = "logo_path"
        case link
        case displayPriority = "display_priority"
        case price
        case currency
        case formattedPrice
    }
    
    var logoUrl: String? {
        guard let logoPath = logoPath else { return nil }
        return "https://image.tmdb.org/t/p/w300\(logoPath)"
    }
    
    // Get platform-specific link (points to JustWatch which shows prices)
    var platformLink: String? {
        return link
    }
    
    // Display price if available
    var displayPrice: String? {
        if let formatted = formattedPrice {
            return formatted
        }
        if let price = price, let currency = currency {
            let symbol = currency == "USD" ? "$" : currency
            return "\(symbol)\(price)"
        }
        return nil
    }
    
    // Deep link URLs for popular platforms
    var deepLinkUrl: URL? {
        guard let link = link else { return nil }
        
        // Map provider names to app deep links
        let providerDeepLinks: [String: String] = [
            "Netflix": "nflx://",
            "Disney Plus": "disneyplus://",
            "Amazon Prime Video": "intent://play/",
            "Hulu": "hulu://",
            "HBO Max": "hbomax://",
            "Apple TV Plus": "tv.apple.com",
            "Paramount Plus": "paramountplus://",
            "Peacock": "peacocktv://"
        ]
        
        // Try to find deep link for this provider
        for (providerName, deepLink) in providerDeepLinks {
            if name.contains(providerName) {
                return URL(string: deepLink)
            }
        }
        
        // Fallback to web link
        return URL(string: link)
    }
}

struct WatchProvidersResponse: Codable {
    let flatrate: [WatchProvider]
    let rent: [WatchProvider]
    let buy: [WatchProvider]
    let link: String?
    let allRegions: [String: WatchProviderRegion]?
    
    enum CodingKeys: String, CodingKey {
        case flatrate, rent, buy, link, allRegions
    }
}

struct WatchProviderRegion: Codable {
    let link: String?
    let flatrate: [WatchProvider]?
    let rent: [WatchProvider]?
    let buy: [WatchProvider]?
}

// MARK: - Movie Video/Trailer
struct MovieVideo: Codable, Identifiable {
    let id: String
    let key: String
    let name: String
    let site: String
    let type: String
    let size: Int?
    let official: Bool
    let publishedAt: String?
    let youtubeUrl: String?
    let thumbnailUrl: String?
    
    var embedUrl: String {
        return "https://www.youtube.com/embed/\(key)"
    }
}

struct MovieVideosResponse: Codable {
    let videos: [MovieVideo]
    let trailers: [MovieVideo]
    let teasers: [MovieVideo]
    let mainTrailer: MovieVideo?
}

// MARK: - Daily Trailer
struct DailyTrailer: Codable, Identifiable {
    let movieId: String
    let movieTitle: String
    let moviePoster: String?
    let movieBackdrop: String?
    let movieRating: Double
    let movieReleaseDate: String?
    let trailerId: String
    let trailerKey: String
    let trailerName: String
    let trailerThumbnail: String
    let youtubeUrl: String
    let publishedAt: String?
    
    var id: String { movieId }
}

// MARK: - Actor Details
struct ActorDetails: Codable, Identifiable {
    let id: Int
    let name: String
    let biography: String?
    let birthday: String?
    let deathday: String?
    let placeOfBirth: String?
    let knownForDepartment: String?
    let profilePath: String?
    let profileUrl: String?
    let popularity: Double
    let gender: Int
    let alsoKnownAs: [String]
    let totalMovies: Int
    let averageRating: String
    let topGenres: [String]
    let profileImages: [ProfileImage]
    let recentMovies: [ActorMovie]
    
    // Enhanced statistics
    let genreDistribution: [GenreCount]
    let careerMilestones: [CareerMilestone]
    let decadeStats: [DecadeStats]
    
    enum CodingKeys: String, CodingKey {
        case id, name, biography, birthday, deathday, placeOfBirth
        case knownForDepartment, profilePath, profileUrl
        case popularity, gender, alsoKnownAs, totalMovies
        case averageRating, topGenres, profileImages, recentMovies
        case genreDistribution, careerMilestones, decadeStats
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        // Required fields - these MUST be in the JSON
        id = try container.decode(Int.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        
        // Optional fields - may or may not be present
        biography = try container.decodeIfPresent(String.self, forKey: .biography)
        birthday = try container.decodeIfPresent(String.self, forKey: .birthday)
        deathday = try container.decodeIfPresent(String.self, forKey: .deathday)
        placeOfBirth = try container.decodeIfPresent(String.self, forKey: .placeOfBirth)
        knownForDepartment = try container.decodeIfPresent(String.self, forKey: .knownForDepartment)
        profilePath = try container.decodeIfPresent(String.self, forKey: .profilePath)
        profileUrl = try container.decodeIfPresent(String.self, forKey: .profileUrl)
        
        // Fields present in backend response - try to decode, fallback to defaults
        if container.contains(.totalMovies) {
            totalMovies = try container.decode(Int.self, forKey: .totalMovies)
        } else {
            totalMovies = 0
        }
        
        if container.contains(.averageRating) {
            averageRating = try container.decode(String.self, forKey: .averageRating)
        } else {
            averageRating = "0.0"
        }
        
        if container.contains(.topGenres) {
            topGenres = try container.decode([String].self, forKey: .topGenres)
        } else {
            topGenres = []
        }
        
        // Fields NOT in backend response - decode if present, otherwise use defaults
        if container.contains(.popularity) {
            popularity = try container.decode(Double.self, forKey: .popularity)
        } else {
            popularity = 0.0
        }
        
        if container.contains(.gender) {
            gender = try container.decode(Int.self, forKey: .gender)
        } else {
            gender = 0
        }
        
        if container.contains(.alsoKnownAs) {
            alsoKnownAs = try container.decode([String].self, forKey: .alsoKnownAs)
        } else {
            alsoKnownAs = []
        }
        
        if container.contains(.profileImages) {
            profileImages = try container.decode([ProfileImage].self, forKey: .profileImages)
        } else {
            profileImages = []
        }
        
        if container.contains(.recentMovies) {
            recentMovies = try container.decode([ActorMovie].self, forKey: .recentMovies)
        } else {
            recentMovies = []
        }
        
        if container.contains(.genreDistribution) {
            genreDistribution = try container.decode([GenreCount].self, forKey: .genreDistribution)
        } else {
            genreDistribution = []
        }
        
        if container.contains(.careerMilestones) {
            careerMilestones = try container.decode([CareerMilestone].self, forKey: .careerMilestones)
        } else {
            careerMilestones = []
        }
        
        if container.contains(.decadeStats) {
            decadeStats = try container.decode([DecadeStats].self, forKey: .decadeStats)
        } else {
            decadeStats = []
        }
    }
    
    init(
        id: Int,
        name: String,
        biography: String? = nil,
        birthday: String? = nil,
        deathday: String? = nil,
        placeOfBirth: String? = nil,
        knownForDepartment: String? = nil,
        profilePath: String? = nil,
        profileUrl: String? = nil,
        popularity: Double = 0.0,
        gender: Int = 0,
        alsoKnownAs: [String] = [],
        totalMovies: Int = 0,
        averageRating: String = "0.0",
        topGenres: [String] = [],
        profileImages: [ProfileImage] = [],
        recentMovies: [ActorMovie] = [],
        genreDistribution: [GenreCount] = [],
        careerMilestones: [CareerMilestone] = [],
        decadeStats: [DecadeStats] = []
    ) {
        self.id = id
        self.name = name
        self.biography = biography
        self.birthday = birthday
        self.deathday = deathday
        self.placeOfBirth = placeOfBirth
        self.knownForDepartment = knownForDepartment
        self.profilePath = profilePath
        self.profileUrl = profileUrl
        self.popularity = popularity
        self.gender = gender
        self.alsoKnownAs = alsoKnownAs
        self.totalMovies = totalMovies
        self.averageRating = averageRating
        self.topGenres = topGenres
        self.profileImages = profileImages
        self.recentMovies = recentMovies
        self.genreDistribution = genreDistribution
        self.careerMilestones = careerMilestones
        self.decadeStats = decadeStats
    }
}

struct ProfileImage: Codable {
    let url: String?
    let aspectRatio: Double
    let height: Int
    let width: Int
}

struct ActorMovie: Codable, Identifiable {
    let id: String
    let title: String
    let character: String
    let releaseDate: String?
    let posterPath: String?
    let posterUrl: String?
    let rating: Double
}

// MARK: - Genre Count
struct GenreCount: Codable, Identifiable {
    let genre: String
    let count: Int
    let percentage: Double
    
    var id: String { genre }
}

// MARK: - Career Milestone
struct CareerMilestone: Codable, Identifiable {
    let year: Int
    let title: String
    let description: String
    let type: String // "breakthrough", "award", "peak", "comeback"
    
    var id: String { "\(year)-\(title)" }
}

// MARK: - Decade Stats
struct DecadeStats: Codable, Identifiable {
    let decade: String // "1990s", "2000s", etc.
    let movieCount: Int
    let averageRating: Double
    let topGenre: String
    let bestMovie: String?
    
    var id: String { decade }
}

// MARK: - Actor Rumor
struct ActorRumor: Codable, Identifiable {
    let id: String
    let actorId: Int
    let actorName: String
    let actorProfileUrl: String?
    let type: String // "upcoming_project", "trending", "recent_release"
    let title: String
    let content: String
    let imageUrl: String?
    let date: String
    let source: String
    let verified: Bool
    
    enum CodingKeys: String, CodingKey {
        case id, rumorId, _id
        case actorId, actorName, actorProfileUrl
        case type, title, content, imageUrl, date, source, verified
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        // Handle id from either 'id', 'rumorId', or '_id' field
        if let idValue = try? container.decode(String.self, forKey: .id) {
            id = idValue
        } else if let rumorId = try? container.decode(String.self, forKey: .rumorId) {
            id = rumorId
        } else {
            // Fallback: try _id (MongoDB format)
            let mongoId = try container.decode(String.self, forKey: ._id)
            id = mongoId
        }
        
        actorId = try container.decode(Int.self, forKey: .actorId)
        actorName = try container.decode(String.self, forKey: .actorName)
        actorProfileUrl = try container.decodeIfPresent(String.self, forKey: .actorProfileUrl)
        type = try container.decode(String.self, forKey: .type)
        title = try container.decode(String.self, forKey: .title)
        content = try container.decode(String.self, forKey: .content)
        imageUrl = try container.decodeIfPresent(String.self, forKey: .imageUrl)
        date = try container.decode(String.self, forKey: .date)
        source = try container.decodeIfPresent(String.self, forKey: .source) ?? "TMDB"
        verified = try container.decodeIfPresent(Bool.self, forKey: .verified) ?? true
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(actorId, forKey: .actorId)
        try container.encode(actorName, forKey: .actorName)
        try container.encodeIfPresent(actorProfileUrl, forKey: .actorProfileUrl)
        try container.encode(type, forKey: .type)
        try container.encode(title, forKey: .title)
        try container.encode(content, forKey: .content)
        try container.encodeIfPresent(imageUrl, forKey: .imageUrl)
        try container.encode(date, forKey: .date)
        try container.encode(source, forKey: .source)
        try container.encode(verified, forKey: .verified)
    }
}

// MARK: - Cinematic Universe Explorer Models

struct ProductionCompany: Codable, Identifiable {
    let id: Int
    let name: String
    let logoUrl: String?
}

struct Writer: Codable, Identifiable {
    let id: Int
    let name: String
    let job: String?
}

struct MovieWithProduction: Codable, Identifiable {
    let id: String
    let title: String
    let synopsis: String?
    let genre: [String]
    let duration: Int
    let releaseDate: String?
    let posterUrl: String?
    let backdropUrl: String?
    let rating: Double
    let actors: [String]?
    let director: String?
    let tmdbId: Int?
    let productionCompanies: [ProductionCompany]
    let writers: [Writer]
    
    var overview: String { synopsis ?? "No description available." }
    var genres: [String] { genre }
}

struct ConstellationNode: Codable, Identifiable {
    let id: String
    let title: String
    let x: Double
    let y: Double
    let size: Double
    let rating: Double?
    let posterUrl: String?
    let releaseDate: String?
    let isCenter: Bool?
}

struct ConstellationLink: Codable {
    let source: String
    let target: String
    let strength: Double
}

struct Constellation: Codable {
    let nodes: [ConstellationNode]
    let links: [ConstellationLink]
    let type: String
}

struct ProductionCompanyExploration: Codable {
    let type: String
    let id: Int
    let name: String
    let logoUrl: String?
    let description: String?
    let headquarters: String?
    let movies: [MovieWithProduction]
    let constellation: Constellation
    let totalMovies: Int
}

struct WriterExploration: Codable {
    let type: String
    let id: Int
    let name: String
    let profileUrl: String?
    let biography: String?
    let movies: [MovieWithProduction]
    let constellation: Constellation
    let totalMovies: Int
}

struct CinematicCousins: Codable {
    let sourceMovie: MovieWithProduction
    let primaryCompany: ProductionCompany
    let primaryWriter: Writer
    let cousins: [MovieWithProduction]
    let connectionStrength: String
    let message: String
}

struct UniverseNode: Codable, Identifiable {
    let id: String
    let title: String
    let x: Double
    let y: Double
    let size: Double
    let rating: Double?
    let posterUrl: String?
    let releaseDate: String?
    let genres: [String]
    let year: Int?
}

struct UniverseLink: Codable {
    let source: String
    let target: String
    let type: String
    let strength: Double
    let sharedGenres: [String]?
}

struct UniverseCluster: Codable {
    let genre: String
    let movieIds: [String]
    let size: Int
}

struct YearRange: Codable {
    let min: Int
    let max: Int
}

struct UniverseStats: Codable {
    let totalMovies: Int
    let averageRating: Double
    let yearRange: YearRange
}

struct CinematicUniverse: Codable {
    let nodes: [UniverseNode]
    let links: [UniverseLink]
    let clusters: [UniverseCluster]
    let stats: UniverseStats
}
