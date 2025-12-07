import Foundation
import Combine

class StatsViewModel: ObservableObject {
    @Published var viewingStats: ViewingStatistics?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedTimeRange: String = "all" // "week", "month", "all"
    @Published var topGenres: [(genre: String, count: Int)] = []
    @Published var moodDistribution: [(mood: String, count: Int)] = []
    
<<<<<<< HEAD
    private let apiBaseURL = "http://localhost:3000"
=======
    private let apiBaseURL = AppConfig.baseURL
>>>>>>> origin/main
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Fetch Statistics
    func fetchStatistics() {
        isLoading = true
        errorMessage = nil
        
        guard let url = URL(string: "\(apiBaseURL)/statistics/viewing") else {
            errorMessage = "URL invalide"
            isLoading = false
            return
        }
        
        URLSession.shared.dataTaskPublisher(for: url)
            .map { $0.data }
            .decode(type: ViewingStatistics.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] stats in
                self?.viewingStats = stats
                self?.processStatistics(stats)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Process Statistics for UI
    private func processStatistics(_ stats: ViewingStatistics) {
        // Top genres
        topGenres = stats.genreBreakdown
            .sorted { $0.value > $1.value }
            .map { (genre: $0.key, count: $0.value) }
            .prefix(5)
            .map { $0 }
        
        // Mood distribution
        moodDistribution = stats.moodTrend
            .sorted { $0.value > $1.value }
            .map { (mood: $0.key, count: $0.value) }
    }
    
    // MARK: - Format Hours
    func formatHours(_ hours: Double) -> String {
        let h = Int(hours)
        let m = Int((hours - Double(h)) * 60)
        if h == 0 {
            return "\(m)min"
        } else if m == 0 {
            return "\(h)h"
        } else {
            return "\(h)h \(m)min"
        }
    }
    
    // MARK: - Get Color for Mood
    func getMoodColor(_ mood: String) -> String {
        switch mood.lowercased() {
        case "happy", "joyful": return "green"
        case "sad", "melancholic": return "blue"
        case "excited", "thrilled": return "red"
        case "relaxed", "calm": return "purple"
        case "thoughtful", "contemplative": return "orange"
        default: return "gray"
        }
    }
    
    // MARK: - Calculate Streak Info
    func getStreakInfo() -> String {
        guard let stats = viewingStats else { return "0 jours" }
        let days = stats.streakDays
        if days == 0 {
            return "Pas encore de films cette semaine"
        } else if days == 1 {
            return "1 jour consécutif 🔥"
        } else {
            return "\(days) jours consécutifs 🔥"
        }
    }
}
