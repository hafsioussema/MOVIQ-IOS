import Foundation
import Combine

@MainActor
class GamificationViewModel: ObservableObject {
    @Published var profile: GamificationProfile?
    @Published var allAchievements: [Achievement] = []
    @Published var allBadges: [Badge] = []
    @Published var allCardSets: [CollectionSet] = []
    @Published var allCards: [Card] = []
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    init() {
        // Optionally load data on init or let the view trigger it
    }
    
    func loadData() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                // Parallel fetching using async let
                async let fetchedProfile = GamificationAPI.shared.getProfile()
                async let fetchedAchievements = GamificationAPI.shared.getAllAchievements()
                async let fetchedBadges = GamificationAPI.shared.getAllBadges()
                async let fetchedCollection = GamificationAPI.shared.getCollection()
                
                // Await all results
                self.profile = try await fetchedProfile
                self.allAchievements = try await fetchedAchievements
                self.allBadges = try await fetchedBadges
                
                let sets = try await fetchedCollection
                self.allCardSets = sets
                self.allCards = sets.flatMap { $0.cards ?? [] }
                
                self.isLoading = false
            } catch {
                print("Failed to load gamification data: \(error)")
                // self.errorMessage = "Failed to load data" // Optional: show error to user
                self.isLoading = false
            }
        }
    }
    
    func equipBadge(userId: String, badgeId: String) {
        isLoading = true
        Task {
            do {
                try await GamificationAPI.shared.equipBadge(userId: userId, badgeId: badgeId)
                // Refresh profile to show updated badge
                self.profile = try await GamificationAPI.shared.getProfile()
                self.isLoading = false
            } catch {
                self.errorMessage = "Failed to equip badge: \(error.localizedDescription)"
                self.isLoading = false
            }
        }
    }
    
    // Helpers
    func getUnlockedAchievements() -> [Achievement] {
        guard let profile = profile else { return [] }
        let unlockedIds = Set(profile.achievements.map { $0.id })
        return allAchievements.filter { unlockedIds.contains($0.id) }
    }
    
    func getLockedAchievements() -> [Achievement] {
        guard let profile = profile else { return allAchievements }
        let unlockedIds = Set(profile.achievements.map { $0.id })
        return allAchievements.filter { !unlockedIds.contains($0.id) }
    }
}
