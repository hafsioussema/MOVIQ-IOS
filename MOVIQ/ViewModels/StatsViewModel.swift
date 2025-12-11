import SwiftUI
import Combine

// MARK: - Stats Period
enum StatsPeriod: CaseIterable {
    case week
    case month
    case year
    case allTime
    
    var title: String {
        switch self {
        case .week: return "Semaine"
        case .month: return "Mois"
        case .year: return "Année"
        case .allTime: return "Total"
        }
    }
}

// MARK: - Stats Model
struct UserStats {
    var moviesWatched: Int
    var actorsDiscovered: Int
    var totalWatchTime: String
    var currentStreak: Int
    var hoursThisWeek: Int
    var averagePerDay: String
    
    var moviesTrend: Double
    var actorsTrend: Double
    var timeTrend: Double
    var streakTrend: Double
}

// MARK: - Activity Data
struct ActivityData: Identifiable {
    let id = UUID()
    let day: String
    let count: Int
}

// MARK: - Genre Data
struct GenreData: Identifiable {
    let id = UUID()
    let name: String
    let count: Int
    let percentage: Double
    let color: Color
}

// MARK: - Top Actor
struct TopActor: Identifiable {
    let id = UUID()
    let name: String
    let moviesCount: Int
    let rank: Int
}

// MARK: - ViewModel
class StatsViewModel: ObservableObject {
    @Published var stats: UserStats
    @Published var activityData: [ActivityData] = []
    @Published var genreData: [GenreData] = []
    @Published var topActors: [TopActor] = []
    @Published var userLevel: Int = 1
    @Published var watchTimeProgress: Double = 0.0
    
    private var cancellables = Set<AnyCancellable>()
    private var currentPeriod: StatsPeriod = .week
    
    init() {
        // Initialisation avec des données par défaut
        self.stats = UserStats(
            moviesWatched: 0,
            actorsDiscovered: 0,
            totalWatchTime: "0h",
            currentStreak: 0,
            hoursThisWeek: 0,
            averagePerDay: "0h",
            moviesTrend: 0,
            actorsTrend: 0,
            timeTrend: 0,
            streakTrend: 0
        )
    }
    
    func loadStats() {
        // Simuler le chargement des données (à remplacer par un appel API)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.loadMockData()
        }
    }
    
    func changePeriod(_ period: StatsPeriod) {
        currentPeriod = period
        loadStats()
    }
    
    private func loadMockData() {
        // Stats principales
        stats = UserStats(
            moviesWatched: 127,
            actorsDiscovered: 45,
            totalWatchTime: "156h 30m",
            currentStreak: 7,
            hoursThisWeek: 12,
            averagePerDay: "1h 45m",
            moviesTrend: 15.5,
            actorsTrend: 8.3,
            timeTrend: -5.2,
            streakTrend: 12.0
        )
        
        // Données d'activité (7 derniers jours)
        activityData = [
            ActivityData(day: "Lun", count: 2),
            ActivityData(day: "Mar", count: 3),
            ActivityData(day: "Mer", count: 1),
            ActivityData(day: "Jeu", count: 4),
            ActivityData(day: "Ven", count: 5),
            ActivityData(day: "Sam", count: 3),
            ActivityData(day: "Dim", count: 2)
        ]
        
        // Genres préférés
        genreData = [
            GenreData(name: "Action", count: 35, percentage: 0.75, color: .red),
            GenreData(name: "Comédie", count: 28, percentage: 0.60, color: .orange),
            GenreData(name: "Drame", count: 25, percentage: 0.53, color: .blue),
            GenreData(name: "Science-Fiction", count: 20, percentage: 0.43, color: .purple),
            GenreData(name: "Thriller", count: 19, percentage: 0.40, color: .pink)
        ]
        
        // Top acteurs
        topActors = [
            TopActor(name: "Leonardo DiCaprio", moviesCount: 12, rank: 1),
            TopActor(name: "Margot Robbie", moviesCount: 10, rank: 2),
            TopActor(name: "Tom Hardy", moviesCount: 9, rank: 3),
            TopActor(name: "Scarlett Johansson", moviesCount: 8, rank: 4),
            TopActor(name: "Ryan Gosling", moviesCount: 7, rank: 5)
        ]
        
        // Niveau utilisateur basé sur le nombre de films
        userLevel = min(stats.moviesWatched / 10, 99)
        
        // Progression du temps de visionnage (objectif: 20h/semaine)
        watchTimeProgress = min(Double(stats.hoursThisWeek) / 20.0, 1.0)
        
        // Animation de la progression
        withAnimation(.spring(response: 1.0, dampingFraction: 0.7)) {
            self.objectWillChange.send()
        }
    }
    
    // Fonction pour charger les vraies données depuis l'API
    func loadStatsFromAPI() {
        guard let url = URL(string: "http://localhost:3000/api/stats/user") else { return }
        
        URLSession.shared.dataTaskPublisher(for: url)
            .map(\.data)
            .decode(type: StatsResponse.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        print("Erreur de chargement des stats: \(error)")
                        // Fallback sur les données mock
                        self.loadMockData()
                    }
                },
                receiveValue: { [weak self] response in
                    self?.updateStats(from: response)
                }
            )
            .store(in: &cancellables)
    }
    
    private func updateStats(from response: StatsResponse) {
        // Mettre à jour les stats avec les données de l'API
        stats = UserStats(
            moviesWatched: response.moviesWatched,
            actorsDiscovered: response.actorsDiscovered,
            totalWatchTime: response.totalWatchTime,
            currentStreak: response.currentStreak,
            hoursThisWeek: response.hoursThisWeek,
            averagePerDay: response.averagePerDay,
            moviesTrend: response.moviesTrend,
            actorsTrend: response.actorsTrend,
            timeTrend: response.timeTrend,
            streakTrend: response.streakTrend
        )
        
        // Convertir les données de l'API en modèles locaux
        activityData = response.activityData.map { ActivityData(day: $0.day, count: $0.count) }
        genreData = response.genreData.map { GenreData(name: $0.name, count: $0.count, percentage: $0.percentage, color: colorForGenre($0.name)) }
        topActors = response.topActors.enumerated().map { index, actor in
            TopActor(name: actor.name, moviesCount: actor.moviesCount, rank: index + 1)
        }
        
        userLevel = min(stats.moviesWatched / 10, 99)
        watchTimeProgress = min(Double(stats.hoursThisWeek) / 20.0, 1.0)
    }
    
    private func colorForGenre(_ genre: String) -> Color {
        switch genre.lowercased() {
        case "action": return .red
        case "comédie", "comedy": return .orange
        case "drame", "drama": return .blue
        case "science-fiction", "sci-fi": return .purple
        case "thriller": return .pink
        case "romance": return .pink
        case "horreur", "horror": return .red
        case "animation": return .green
        default: return .gray
        }
    }
}

// MARK: - API Response Models
struct StatsResponse: Codable {
    let moviesWatched: Int
    let actorsDiscovered: Int
    let totalWatchTime: String
    let currentStreak: Int
    let hoursThisWeek: Int
    let averagePerDay: String
    let moviesTrend: Double
    let actorsTrend: Double
    let timeTrend: Double
    let streakTrend: Double
    let activityData: [ActivityDataResponse]
    let genreData: [GenreDataResponse]
    let topActors: [TopActorResponse]
}

struct ActivityDataResponse: Codable {
    let day: String
    let count: Int
}

struct GenreDataResponse: Codable {
    let name: String
    let count: Int
    let percentage: Double
}

struct TopActorResponse: Codable {
    let name: String
    let moviesCount: Int
}
