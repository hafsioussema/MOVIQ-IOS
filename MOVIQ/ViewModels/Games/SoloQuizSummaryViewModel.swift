import Foundation

class SoloQuizSummaryViewModel: ObservableObject {

    let score: Int
    let correct: Int
    let total: Int
    let difficulty: String
    let timeSpent: Int

    let onRetry: () -> Void
    let onGoBack: () -> Void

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

    // MARK: - Medal Based on Performance
    var medalImage: String {
        switch correct {
        case 8...10: return "medal_gold"
        case 5...7:  return "medal_gold"
        default:     return "medal_gold"
        }
    }

    // MARK: - Time Formatting
    var formattedTime: String {
        let minutes = timeSpent / 60
        let seconds = timeSpent % 60
        return String(format: "%02d:%02d", minutes, seconds)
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
