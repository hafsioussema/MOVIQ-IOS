import Foundation
import Combine

class StatsViewModel: ObservableObject {
    @Published var viewingStats: ViewingStatistics?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedTimeRange: String = "all" // "week", "month", "all"
    @Published var topGenres: [(genre: String, count: Int)] = []
    @Published var moodDistribution: [(mood: String, count: Int)] = []
    
    private let apiBaseURL = AppConfig.baseURL
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Fetch Statistics
    func fetchStatistics() {
        isLoading = true
        errorMessage = nil
        
        guard let url = URL(string: "\(apiBaseURL)/api/recommendations/users/me/statistics") else {
            errorMessage = "URL invalide"
            isLoading = false
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        if let token = AuthService.shared.getToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        URLSession.shared.dataTaskPublisher(for: request)
            .map { $0.data }
            .decode(type: ViewingStatistics.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = error.localizedDescription
                    print("Stats fetch error: \(error)")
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
