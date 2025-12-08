import SwiftUI
import Combine

class UnscrambleGameViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var questions: [UnscrambleQuestion] = []
    @Published var currentIndex: Int = 0
    @Published var userAnswer: String = ""
    @Published var score: Int = 0
    @Published var isLoading: Bool = false
    @Published var gameFinished: Bool = false
    @Published var feedbackMessage: String? = nil
    @Published var isCorrect: Bool = false // To style feedback
    
    // MARK: - Computed Properties
    var currentQuestion: UnscrambleQuestion? {
        guard questions.indices.contains(currentIndex) else { return nil }
        return questions[currentIndex]
    }
    
    var totalQuestions: Int {
        questions.count
    }
    
    // MARK: - Game Logic
    
    @MainActor
    func loadQuestions(difficulty: String = "medium") {
        isLoading = true
        Task {
            do {
                let fetchedQuestions = try await UnscrambleTitleAPI.shared.generateQuestions(
                    rounds: 5,
                    difficulty: difficulty
                )
                self.questions = fetchedQuestions
                self.currentIndex = 0
                self.userAnswer = ""
                self.score = 0
                self.gameFinished = false
                self.feedbackMessage = nil
                self.isLoading = false
            } catch {
                print("Error loading questions: \(error)")
                self.isLoading = false
            }
        }
    }
    
    @MainActor
    func submitAnswer() {
        guard let question = currentQuestion else { return }
        
        // Local Validation (Robust)
        let normalizedUser = userAnswer.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let normalizedCorrect = question.correctTitle.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        
        if normalizedUser == normalizedCorrect {
            // Correct locally
            self.score += 300
            self.feedbackMessage = "Correct! \(question.correctTitle)"
            self.isCorrect = true
        } else {
            // Fallback to API or just mark incorrect
            // Let's try API just in case there's some fuzzy matching logic on server, 
            // but usually local exact match (normalized) is what we want.
            // For now, if local fails, we'll assume incorrect but let's call API to be sure?
            // Actually, the user's issue was "Correct answer marked wrong". 
            // Local check fixes that. If they type "Forrest Gump" and it matches "forrest gump", we are good.
            
            Task {
                do {
                    let result = try await UnscrambleTitleAPI.shared.validateAnswer(
                        userAnswer: userAnswer,
                        correctAnswer: question.correctTitle
                    )
                    
                    if result.correct {
                        self.score += 300
                        self.feedbackMessage = "Correct! \(question.correctTitle)"
                        self.isCorrect = true
                    } else {
                        self.feedbackMessage = "Incorrect. It was \(question.correctTitle)"
                        self.isCorrect = false
                    }
                } catch {
                    print("Error validating answer: \(error)")
                    // If API fails, rely on local result (which was false here)
                    self.feedbackMessage = "Incorrect. It was \(question.correctTitle)"
                    self.isCorrect = false
                }
            }
        }
    }
    
    func nextQuestion() {
        if currentIndex < totalQuestions - 1 {
            currentIndex += 1
            userAnswer = ""
            feedbackMessage = nil
        } else {
            gameFinished = true
        }
    }
    
    @MainActor
    func restartGame() {
        loadQuestions()
    }
}
