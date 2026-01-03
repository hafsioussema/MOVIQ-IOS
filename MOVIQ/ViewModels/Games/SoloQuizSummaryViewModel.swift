import Foundation

class SoloQuizSummaryViewModel: ObservableObject {

    let score: Int
    let correct: Int
    let total: Int
    let difficulty: String
    let timeSpent: Int

    let onRetry: () -> Void
    let onGoBack: () -> Void
    
    @Published var gamificationResult: GamificationGameResult? = nil

    init(score: Int,
         correct: Int,
         total: Int,
         difficulty: String,
         timeSpent: Int,
         onRetry: @escaping () -> Void,
         onGoBack: @escaping () -> Void) {

        self.score = score
        self.correct = correct
        self.total = total
        self.difficulty = difficulty
        self.timeSpent = timeSpent
        self.onRetry = onRetry
        self.onGoBack = onGoBack
    }
    
    // MARK: - Submit Score
    @MainActor
    func submitScore() {
        guard let userId = AuthService.shared.getUserId() else {
            print("❌ No User ID found, cannot submit score")
            return
        }
        
        let capitalizedDifficulty = difficulty.capitalized
        
        let submission = ScoreSubmission(
            userId: userId,
            username: "Player",
            gameMode: "solo-quiz",
            totalScore: score,
            difficulty: capitalizedDifficulty,
            baseScore: score,
            difficultyMultiplier: 1.0,
            timeBonus: 0,
            timeTaken: Double(timeSpent),
            correctAnswers: correct,
            totalQuestions: total
        )
        
        Task {
            do {
                let response = try await ScoreService.shared.submitScore(submission: submission)
                self.gamificationResult = response.gamification
                print("✅ Score submitted! XP Gained: \(response.gamification?.xpGained ?? 0)")
            } catch {
                print("❌ Failed to submit score: \(error)")
            }
        }
    }
}

// MARK: - Preview Model
extension SoloQuizSummaryViewModel {
    static var preview: SoloQuizSummaryViewModel {
        SoloQuizSummaryViewModel(
            score: 700,
            correct: 7,
            total: 10,
            difficulty: "easy",
            timeSpent: 93,
            onRetry: {},
            onGoBack: {}
        )
    }
}
