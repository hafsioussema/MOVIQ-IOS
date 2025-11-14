import Foundation
import Combine

class SuggestionViewModel: ObservableObject {
    @Published var suggestion: QuickSuggestion?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedMood: String = "all"
    @Published var availableMinutes: Int = 120
    @Published var historyOfSuggestions: [QuickSuggestion] = []
    
    private let apiBaseURL = "http://localhost:3000"
    private var cancellables = Set<AnyCancellable>()
    
    let moods = ["all", "happy", "sad", "excited", "relaxed", "thrilled", "thoughtful"]
    let durations = [30, 60, 90, 120, 150, 180, 240]
    
    // MARK: - Get Quick Suggestion
    func getQuickSuggestion() {
        isLoading = true
        errorMessage = nil
        
        let mood = selectedMood == "all" ? nil : selectedMood
        
        var urlComponents = URLComponents(string: "\(apiBaseURL)/recommendations/quick")
        var queryItems: [URLQueryItem] = []
        
        if let m = mood {
            queryItems.append(URLQueryItem(name: "mood", value: m))
        }
        queryItems.append(URLQueryItem(name: "availableTime", value: String(availableMinutes)))
        
        urlComponents?.queryItems = queryItems
        
        guard let url = urlComponents?.url else {
            errorMessage = "URL invalide"
            isLoading = false
            return
        }
        
        URLSession.shared.dataTaskPublisher(for: url)
            .map { $0.data }
            .decode(type: QuickSuggestion.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = "Erreur: \(error.localizedDescription)"
                }
            } receiveValue: { [weak self] suggestion in
                self?.suggestion = suggestion
                self?.historyOfSuggestions.insert(suggestion, at: 0)
                if self?.historyOfSuggestions.count ?? 0 > 20 {
                    self?.historyOfSuggestions.removeLast()
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Format Duration
    func formatDuration(_ minutes: Int) -> String {
        if minutes < 60 {
            return "\(minutes)m"
        } else {
            let hours = minutes / 60
            let mins = minutes % 60
            return mins > 0 ? "\(hours)h\(mins)m" : "\(hours)h"
        }
    }
}
