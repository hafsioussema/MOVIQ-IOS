import Foundation
import Combine

class RouletteDailyLimitViewModel: ObservableObject {
    @Published var dailyLimitStatus: DailyLimitStatus?
    @Published var weeklyStats: WeeklyStatsResponse?
    @Published var bonusClaimResult: String?
    @Published var lastUnlockedReward: String?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let rouletteService = RouletteService.shared
    private var cancellables = Set<AnyCancellable>()

    func loadDailyLimitStatus() {
        isLoading = true
        errorMessage = nil

        Task {
            do {
                let status = try await rouletteService.getDailyLimitStatus()
                
                DispatchQueue.main.async {
                    let previousRewards = self.dailyLimitStatus?.unlockedRewards ?? []
                    let newRewards = status.unlockedRewards.filter { !previousRewards.contains($0) }
                    
                    if !newRewards.isEmpty {
                        self.lastUnlockedReward = newRewards.first
                    }
                    
                    self.dailyLimitStatus = status
                    self.isLoading = false
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }

    func claimDailyBonus() {
        isLoading = true
        errorMessage = nil

        Task {
            do {
                let response = try await rouletteService.claimDailyBonus()
                
                DispatchQueue.main.async {
                    self.bonusClaimResult = response.message
                    self.loadDailyLimitStatus()
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }

    func loadWeeklyStats() {
        isLoading = true
        errorMessage = nil

        Task {
            do {
                let stats = try await rouletteService.getWeeklyStats()
                
                DispatchQueue.main.async {
                    self.weeklyStats = stats
                    self.isLoading = false
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }

    func clearLastReward() {
        lastUnlockedReward = nil
    }

    func clearBonusClaimResult() {
        bonusClaimResult = nil
    }
}
