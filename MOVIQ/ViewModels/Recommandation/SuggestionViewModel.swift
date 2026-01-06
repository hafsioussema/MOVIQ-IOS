import Foundation
import Combine
import SwiftUI

class SuggestionViewModel: ObservableObject {
    @Published var suggestion: QuickSuggestion?
    @Published var suggestions: [Movie] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedMoods: Set<String> = []
    @Published var availableMinutes: Int = 120
    @Published var historyOfSuggestions: [QuickSuggestion] = []
    @Published var selectedDuration: Int = 0
    
    private var allRecommendations: [Movie] = []
    private var currentPage: Int = 0
    private let itemsPerPage: Int = 5
    private var isLoadingMore: Bool = false
    @Published var showingList: Bool = false
    
    private let recommendationService = RecommendationService.shared
    
    let moods = ["Happy", "Sad", "Excited", "Bored", "Relaxed", "Stressed", "Angry", "Romantic", "Lonely", "Tired"]
    let durations = [0, 90, 120, 121]
    
    // MARK: - Toggle Mood
    func toggleMood(_ mood: String) {
        if selectedMoods.contains(mood) {
            selectedMoods.remove(mood)
        } else {
            // Auto-resolve conflicts: specific pairs cannot coexist
            let conflicting = getConflictingMoods(for: mood)
            for conflict in conflicting {
                if selectedMoods.contains(conflict) {
                    selectedMoods.remove(conflict)
                }
            }
            selectedMoods.insert(mood)
        }
    }
    
    // MARK: - Check Conflicts
    private func getConflictingMoods(for newMood: String) -> [String] {
        let conflicts: [String: [String]] = [
            "Happy": ["Sad", "Angry", "Stressed", "Lonely", "Bored", "Depressed"],
            "Sad": ["Happy", "Excited", "Relaxed"],
            "Excited": ["Sad", "Bored", "Tired", "Relaxed", "Calm"],
            "Bored": ["Excited", "Stressed", "Happy", "Angry"],
            "Relaxed": ["Stressed", "Angry", "Excited", "Anxious", "Scared"],
            "Stressed": ["Relaxed", "Bored", "Happy", "Calm"],
            "Angry": ["Happy", "Relaxed", "Bored", "Calm"],
            "Tired": ["Excited", "Energetic"],
            "Romantic": ["Angry"], // Hard to be romantic when angry
            "Lonely": ["Happy"]
        ]
        
        return conflicts[newMood] ?? []
    }
    
    // MARK: - Get Quick Suggestion
    func getQuickSuggestion() {
        if selectedMoods.isEmpty {
            errorMessage = "Please select at least one mood"
            return
        }
        
        withAnimation {
            isLoading = true
            suggestion = nil // Force UI reset to show loading state effectively
            errorMessage = nil
        }
        
        suggestions = []
        allRecommendations = []
        currentPage = 0
        
        let currentMoods = selectedMoods.joined(separator: ",")
        let currentTime = availableMinutes
        
        print("🧠 Getting suggestion for moods: \(currentMoods)")
        
        Task {
            do {
                // Get the main suggestion
                let suggestion = try await recommendationService.getQuickSuggestion(
                    mood: currentMoods,
                    availableTime: currentTime
                )
                
                // Get similar movies based on the suggestion
                async let similarMovies = recommendationService.getRecommendations(
                    mood: currentMoods,
                    availableTime: currentTime,
                    limit: 10
                )
                
                // Process both results
                let (_, movies) = try await (suggestion, similarMovies)
                
                DispatchQueue.main.async {
                    // Update the main suggestion
                    self.suggestion = suggestion
                    
                    // Add to history
                    self.historyOfSuggestions.insert(suggestion, at: 0)
                    if self.historyOfSuggestions.count > 20 {
                        self.historyOfSuggestions.removeLast()
                    }
                    
                    // Update similar movies
                    self.suggestions = movies.filter { $0.id != suggestion.movie.id }.prefix(10).map { $0 }
                    
                    self.isLoading = false
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = "Error: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }
    
    // MARK: - Get Multiple Recommendations
    func getMultipleSuggestions(limit: Int = 20) {
        if selectedMoods.isEmpty {
            errorMessage = "Please select at least one mood"
            return
        }
        
        isLoading = true
        errorMessage = nil
        suggestions = []
        showingList = true
        
        let currentMoods = selectedMoods.joined(separator: ",")
        let currentTime = availableMinutes
        
        print("🔄 Fetching ALL recommendations for mood: \(currentMoods)")
        
        Task {
            do {
                let movies = try await recommendationService.getRecommendations(
                    mood: currentMoods,
                    availableTime: currentTime,
                    limit: limit
                )
                
                DispatchQueue.main.async {
                    print("✅ Got \(movies.count) movies from API")
                    self.suggestions = movies
                    self.isLoading = false
                    print("🌟 Displaying \(movies.count) movies")
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = "Error: \(error.localizedDescription)"
                    self.isLoading = false
                    print("❌ Error: \(error)")
                }
            }
        }
    }
    
    // MARK: - Load Next Page
    func loadNextPage() {
        let startIndex = currentPage * itemsPerPage
        let endIndex = min(startIndex + itemsPerPage, allRecommendations.count)
        
        print("📍 Current page: \(currentPage), Start: \(startIndex), End: \(endIndex), Total: \(allRecommendations.count)")
        
        if startIndex < allRecommendations.count {
            let pageMovies = Array(allRecommendations[startIndex..<endIndex])
            suggestions.append(contentsOf: pageMovies)
            currentPage += 1
            print("📄 Loaded page \(currentPage) with \(pageMovies.count) movies. Total suggestions: \(suggestions.count)")
        } else {
            errorMessage = "No more movies available"
            print("⚠️ No more movies to load")
        }
    }
    
    // MARK: - Submit Feedback
    func submitFeedback(movieId: String, feedback: String) {
        Task {
            do {
                let _ = try await recommendationService.submitMovieFeedback(
                    movieId: movieId,
                    feedback: feedback
                )
                
                DispatchQueue.main.async {
                    print("✅ Feedback submitted successfully")
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = "Failed to submit feedback: \(error.localizedDescription)"
                }
            }
        }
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
    
    // MARK: - Load History from Backend
    func loadSuggestionHistory() {
        Task {
            do {
                let history = try await recommendationService.getSuggestionHistory(limit: 20)
                DispatchQueue.main.async {
                    self.historyOfSuggestions = history
                    print("✅ Loaded \(history.count) suggestions from history")
                }
            } catch {
                DispatchQueue.main.async {
                    print("❌ Failed to load history: \(error.localizedDescription)")
                }
            }
        }
    }
    
    // MARK: - Clear Suggestions
    func clearSuggestions() {
        suggestion = nil
        suggestions = []
        allRecommendations = []
        currentPage = 0
        errorMessage = nil
    }
    
    // MARK: - Reset
    func reset() {
        suggestion = nil
        suggestions = []
        selectedMoods = []
        selectedDuration = 0
        errorMessage = nil
    }
}
