import SwiftUI
import Combine

class ReplaySceneGameViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var questions: [ReplaySceneQuestion] = []
    @Published var currentIndex: Int = 0
    @Published var selectedAnswer: String? = nil
    @Published var score: Int = 0
    @Published var isLoading: Bool = false
    @Published var gameFinished: Bool = false
    @Published var currentCategory: String = "General"
    @Published var isAnswerCorrect: Bool? = nil
    @Published var showConfetti: Bool = false
    @Published var showWrongAnswer: Bool = false
    @Published var shakeOffset: CGFloat = 0
    
    // MARK: - Computed Properties
    @Published var timeRemaining: Int = 30
    private var timer: AnyCancellable?
    
    // MARK: - Computed Properties
    var currentQuestion: ReplaySceneQuestion? {
        guard questions.indices.contains(currentIndex) else { return nil }
        return questions[currentIndex]
    }
    
    var totalQuestions: Int {
        questions.count
    }
    
    // MARK: - Game Logic
    
    @MainActor
    func loadQuestions(difficulty: String = "medium", category: String = "All") {
        isLoading = true
        self.gamificationResult = nil
        self.currentCategory = category
        stopTimer()
        Task {
            do {
                let fetchedQuestions = try await ReplaySceneAPI.shared.generateQuestions(
                    rounds: 5,
                    difficulty: difficulty,
                    category: category
                )
                self.questions = fetchedQuestions
                self.currentIndex = 0
                self.selectedAnswer = nil
                self.score = 0
                self.gameFinished = false
                self.isAnswerCorrect = nil
                self.isLoading = false
                self.startTimer()
            } catch {
                print("Error loading questions: \(error)")
                self.isLoading = false
            }
        }
    }
    
    func selectAnswer(_ answer: String) {
        selectedAnswer = answer
    }
    
    @MainActor
    func submitAnswerAndGoNext() {
        guard let question = currentQuestion, let answer = selectedAnswer else { return }
        guard isAnswerCorrect == nil else { return } // Prevent double submission
        
        stopTimer()
        
        Task {
            do {
                // Try API validation first
                let result = try await ReplaySceneAPI.shared.validateAnswer(
                    userAnswer: answer,
                    correctAnswer: question.correctAnswer
                )
                
                self.isAnswerCorrect = result.correct
                
                if result.correct {
                    // Fixed scoring: 300 points per correct answer (matching Android)
                    self.score += 300
                    
                    // Show feedback for 1.5 seconds
                    try? await Task.sleep(nanoseconds: 1_500_000_000)
                    
                    if self.currentIndex < self.totalQuestions - 1 {
                        self.currentIndex += 1
                        self.selectedAnswer = nil
                        self.isAnswerCorrect = nil
                        self.startTimer()
                    } else {
                        self.gameFinished = true
                        self.submitFinalScore()
                    }
                } else {
                    // Wrong answer - show feedback for 0.8 seconds
                    try? await Task.sleep(nanoseconds: 800_000_000)
                    
                    if self.currentIndex < self.totalQuestions - 1 {
                        self.currentIndex += 1
                        self.selectedAnswer = nil
                        self.isAnswerCorrect = nil
                        self.startTimer()
                    } else {
                        self.gameFinished = true
                        self.submitFinalScore()
                    }
                }
            } catch {
                // Fallback to local validation if API fails
                let isCorrect = answer == question.correctAnswer
                self.isAnswerCorrect = isCorrect
                
                if isCorrect {
                    self.score += 300
                    
                    try? await Task.sleep(nanoseconds: 1_500_000_000)
                    
                    if self.currentIndex < self.totalQuestions - 1 {
                        self.currentIndex += 1
                        self.selectedAnswer = nil
                        self.isAnswerCorrect = nil
                        self.startTimer()
                    } else {
                        self.gameFinished = true
                        self.submitFinalScore()
                    }
                } else {
                    try? await Task.sleep(nanoseconds: 800_000_000)
                    
                    if self.currentIndex < self.totalQuestions - 1 {
                        self.currentIndex += 1
                        self.selectedAnswer = nil
                        self.isAnswerCorrect = nil
                        self.startTimer()
                    } else {
                        self.gameFinished = true
                        self.submitFinalScore()
                    }
                }
            }
        }
    }
    
    @MainActor
    func restartGame() {
        loadQuestions()
    }
    
    // MARK: - Gamification
    @Published var gamificationResult: GamificationGameResult? = nil
    
    @MainActor
    func submitFinalScore() {
        guard let userId = AuthService.shared.getUserId() else {
            print("❌ No User ID found, cannot submit score")
            return
        }
        
        let difficultyMultiplier = 1.0 // Adjust based on difficulty if needed
        let totalQuestions = questions.count
        let correctAnswers = score / 300 // Approximation based on scoring logic
        
        let submission = ScoreSubmission(
            userId: userId,
            username: "Player", // Backend might fetch real username
            gameMode: "replay-scene",
            totalScore: score,
            difficulty: "Medium",
            baseScore: score,
            difficultyMultiplier: difficultyMultiplier,
            timeBonus: 0,
            timeTaken: 0.0,
            correctAnswers: correctAnswers,
            totalQuestions: totalQuestions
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
    
    // MARK: - Timer Logic
    private func startTimer() {
        timeRemaining = 30
        timer?.cancel()
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                if self.timeRemaining > 0 {
                    self.timeRemaining -= 1
                } else {
                    // Time's up!
                    self.handleTimeout()
                }
            }
    }
    
    private func stopTimer() {
        timer?.cancel()
        timer = nil
    }
    
    private func handleTimeout() {
        stopTimer()
        // Treat as wrong answer or just move next?
        // Usually move next.
        if self.currentIndex < self.totalQuestions - 1 {
            self.currentIndex += 1
            self.selectedAnswer = nil
            self.startTimer()
        } else {
            self.gameFinished = true
            Task { @MainActor in
                self.submitFinalScore()
            }
        }
    }
}
