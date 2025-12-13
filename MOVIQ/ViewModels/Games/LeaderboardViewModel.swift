import SwiftUI
import Foundation

class LeaderboardViewModel: ObservableObject {
    
    @Published var leaderboard: [LeaderboardEntryR] = []
    @Published var userStats: GameUserStats? = nil
    @Published var userRank: Int? = nil
    @Published var isLoading: Bool = false
    @Published var isRefreshing: Bool = false
    @Published var errorMessage: String? = nil
    
    private var hasLoaded = false
    private let scoreService = ScoreService.shared
    
    func loadLeaderboard(userId: String? = nil) {
        if hasLoaded {
            print("⏭️ Leaderboard already loaded, skipping")
            return
        }
        
        hasLoaded = true
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                print("🔄 Fetching leaderboard...")
                let fetchedLeaderboard = try await scoreService.getLeaderboard(gameMode: "emoji-movie")
                print("✅ Fetched \(fetchedLeaderboard.count) leaderboard entries")
                
                await MainActor.run {
                    self.leaderboard = fetchedLeaderboard
                    print("✅ Leaderboard state updated")
                }
                
                // Fetch user stats and rank if userId is provided
                if let userId = userId {
                    print("🔄 Fetching user stats for \(userId)...")
                    let fetchedStats = try await scoreService.getUserStats(userId: userId)
                    print("✅ Fetched user stats: \(String(describing: fetchedStats))")
                    
                    await MainActor.run {
                        self.userStats = fetchedStats
                        print("✅ UserStats state updated")
                    }
                    
                    print("🔄 Fetching user rank for \(userId)...")
                    let fetchedRank = try await scoreService.getUserRank(userId: userId, gameMode: "emoji-movie")
                    print("✅ Fetched user rank: \(String(describing: fetchedRank))")
                    
                    await MainActor.run {
                        self.userRank = fetchedRank
                        print("✅ UserRank state updated")
                    }
                }
                
                print("✅ All data loaded successfully")
                await MainActor.run {
                    self.isLoading = false
                }
            } catch {
                print("❌ Error loading leaderboard: \(error)")
                await MainActor.run {
                    self.errorMessage = "Failed to load leaderboard: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }
    
    func refresh(userId: String? = nil) {
        hasLoaded = false // Reset to allow reload
        isRefreshing = true
        errorMessage = nil
        
        Task {
            do {
                let fetchedLeaderboard = try await scoreService.getLeaderboard(gameMode: "emoji-movie")
                
                await MainActor.run {
                    self.leaderboard = fetchedLeaderboard
                }
                
                if let userId = userId {
                    let fetchedStats = try await scoreService.getUserStats(userId: userId)
                    let fetchedRank = try await scoreService.getUserRank(userId: userId, gameMode: "emoji-movie")
                    
                    await MainActor.run {
                        self.userStats = fetchedStats
                        self.userRank = fetchedRank
                    }
                }
                
                print("✅ Leaderboard refreshed")
                await MainActor.run {
                    self.isRefreshing = false
                    self.hasLoaded = true
                }
            } catch {
                print("❌ Error refreshing leaderboard: \(error)")
                await MainActor.run {
                    self.errorMessage = "Failed to refresh leaderboard: \(error.localizedDescription)"
                    self.isRefreshing = false
                }
            }
        }
    }
    
    func clearError() {
        errorMessage = nil
    }
}

