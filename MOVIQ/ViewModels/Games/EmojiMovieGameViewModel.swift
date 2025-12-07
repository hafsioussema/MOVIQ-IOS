import SwiftUI
<<<<<<< HEAD
import Combine
=======

>>>>>>> origin/main

// result saver
struct EmojiMovieAnswerResult: Identifiable {
    let id = UUID()
    let question: EmojiMovieQuestion
    let userAnswer: String
    let isCorrect: Bool
<<<<<<< HEAD
    let score: Int
    let timeRemaining: Int
=======
>>>>>>> origin/main
}

class EmojiMovieGameViewModel: ObservableObject {
    
    // MARK: Published Game State
    @Published var questions: [EmojiMovieQuestion] = []
    @Published var currentIndex: Int = 0
    @Published var userAnswer: String = ""
    @Published var score: Int = 0
    @Published var showConfetti: Bool = false
    @Published var showSummary: Bool = false
    @Published var isAnswerSubmitted: Bool = false
    @Published var isCheckingAnswer: Bool = false
    @Published var lastAnswerCorrect: Bool? = nil
    @Published var isLoading: Bool = true
    @Published var results: [EmojiMovieAnswerResult] = []
<<<<<<< HEAD
    
    // Timer
    @Published var timeRemaining: Int = 30
    private var timer: AnyCancellable?

=======

    
>>>>>>> origin/main
    let totalRounds: Int
    let selectedDifficulty: String
    let selectedCategory: String
    
    // MARK: Init
    init(totalRounds: Int, difficulty: String = "Easy", category: String = "All") {
        self.totalRounds = totalRounds
        self.selectedDifficulty = difficulty
        self.selectedCategory = category
        loadQuestions()
    }
    
    // MARK: Load Questions from API
    func loadQuestions() {
        print("🔥 loadQuestions CALLED — rounds=\(totalRounds), diff=\(selectedDifficulty), cat=\(selectedCategory)")
        
        isLoading = true
        
        Task {
            do {
                let response = try await EmojiMovieAPI.shared.generateQuestions(
                    rounds: totalRounds,
                    difficulty: selectedDifficulty,
                    category: selectedCategory
                )
                
                print("🔥 API RESPONSE RECEIVED — size=\(response.count)")
                
                // Convert DTOs to EmojiMovieQuestion
                await MainActor.run {
                    self.questions = response.map { dto in
                        EmojiMovieQuestion(emojis: dto.emojis, answer: dto.answer)
                    }
                    
                    // ✅ FULL RESET OF GAME STATE
                    self.currentIndex = 0
                    self.userAnswer = ""
                    self.score = 0
                    self.results.removeAll()
                    self.showSummary = false
                    self.isAnswerSubmitted = false
                    self.lastAnswerCorrect = nil
                    self.showConfetti = false
                    self.isCheckingAnswer = false
                    self.isLoading = false
<<<<<<< HEAD
                    
                    self.startTimer()
=======
>>>>>>> origin/main
                }
                
            } catch {
                print("❌ ERROR in loadQuestions: \(error)")
                await MainActor.run {
                    self.isLoading = false
                    // Keep empty questions array on error
                    self.questions = []
                }
            }
        }
    }
<<<<<<< HEAD
    
    // MARK: Timer Logic
    func startTimer() {
        stopTimer()
        timeRemaining = 30
        
        timer = Timer.publish(every: 1.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                
                if self.timeRemaining > 0 {
                    self.timeRemaining -= 1
                } else {
                    self.stopTimer()
                    if !self.isAnswerSubmitted {
                        self.submitAnswer() // Auto-submit on timeout
                    }
                }
            }
    }
    
    func stopTimer() {
        timer?.cancel()
        timer = nil
    }
=======
  
    
    

>>>>>>> origin/main
    
    // MARK: Submit Answer
    func submitAnswer() {
        print("🔥 SUBMIT CLICKED — userAnswer=\(userAnswer), index=\(currentIndex)")
        
<<<<<<< HEAD
        // Allow empty answer if it's a timeout (timeRemaining == 0)
        if userAnswer.isEmpty && timeRemaining > 0 {
=======
        guard !userAnswer.isEmpty else {
>>>>>>> origin/main
            print("⚠️ Blank answer ignored")
            return
        }
        
        guard !isAnswerSubmitted && !isCheckingAnswer else {
            print("⌛ Already checking / already submitted")
            return
        }
        
        guard currentIndex < questions.count else {
            print("❌ No question for index \(currentIndex)")
            return
        }
        
<<<<<<< HEAD
        // Stop timer immediately
        stopTimer()
        
        let current = questions[currentIndex]
        isCheckingAnswer = true
        
        Task {
            var isCorrect = false
            
            // If answer is blank (timeout), it's wrong
            if userAnswer.isEmpty {
                isCorrect = false
            } else {
                // 1. Try simple local normalization first for speed (Matches Android)
                let normalizedUser = self.normalize(self.userAnswer)
                let normalizedAnswer = self.normalize(current.answer)
                
                if normalizedUser == normalizedAnswer {
                    isCorrect = true
                } else {
                    // 2. If no exact match, use AI verification
                    do {
                        let response = try await EmojiMovieAPI.shared.validateAnswer(
                            userAnswer: userAnswer,
                            correctAnswer: current.answer
                        )
                        isCorrect = response.similarity >= 0.8 || response.correct
                    } catch {
                        print("❌ API ERROR: \(error)")
                        isCorrect = false 
                    }
                }
            }
            
            let questionScore = isCorrect ? calculateQuestionScore() : 0
            
            await MainActor.run {
                self.lastAnswerCorrect = isCorrect
                
                if isCorrect {
                    self.score += questionScore
                    self.triggerConfetti()
                }
                
                // Save result for summary
                let result = EmojiMovieAnswerResult(
                    question: current,
                    userAnswer: self.userAnswer,
                    isCorrect: isCorrect,
                    score: questionScore,
                    timeRemaining: self.timeRemaining
                )
                self.results.append(result)
                
                self.isAnswerSubmitted = true
                self.isCheckingAnswer = false
            }
        }
    }
    
    private func calculateQuestionScore() -> Int {
        let difficultyMultiplier: Double
        switch selectedDifficulty {
        case "Easy": difficultyMultiplier = 1.0
        case "Medium": difficultyMultiplier = 1.5
        case "Hard": difficultyMultiplier = 2.0
        case "Expert": difficultyMultiplier = 2.5
        default: difficultyMultiplier = 1.0
        }
        
        let baseScore = 100.0
        let timeRatio = Double(timeRemaining) / 30.0
        let timeBonus = 50.0 * timeRatio
        
        return Int((baseScore * difficultyMultiplier) + timeBonus)
    }
=======
        let current = questions[currentIndex]
        
        isCheckingAnswer = true
        
        Task {
            do {
                let response = try await EmojiMovieAPI.shared.validateAnswer(
                    userAnswer: userAnswer,
                    correctAnswer: current.answer
                )
                
                let isCorrect = response.similarity >= 0.8 || response.correct
                
                await MainActor.run {
                    self.lastAnswerCorrect = isCorrect
                    
                    if isCorrect {
                        self.score += 1
                    }
                    
                    // Save result for summary
                    let result = EmojiMovieAnswerResult(
                        question: current,
                        userAnswer: self.userAnswer,
                        isCorrect: isCorrect
                    )
                    self.results.append(result)
                    
                    if isCorrect {
                        self.triggerConfetti()
                    }
                    
                    // ✅ feedback only after API finishes
                    self.isAnswerSubmitted = true
                    self.isCheckingAnswer = false
                }
                
            } catch {
                print("❌ API ERROR: \(error)")
                await MainActor.run {
                    self.isCheckingAnswer = false
                    // Fallback to simple string comparison on error
                    let normalizedUser = self.normalize(self.userAnswer)
                    let normalizedAnswer = self.normalize(current.answer)
                    let isCorrect = (normalizedUser == normalizedAnswer)
                    
                    self.lastAnswerCorrect = isCorrect
                    if isCorrect {
                        self.score += 1
                        self.triggerConfetti()
                    }
                    
                    let result = EmojiMovieAnswerResult(
                        question: current,
                        userAnswer: self.userAnswer,
                        isCorrect: isCorrect
                    )
                    self.results.append(result)
                    self.isAnswerSubmitted = true
                }
            }
        }
    }
>>>>>>> origin/main

    // Normalize strings for comparison (fallback)
    func normalize(_ text: String) -> String {
        text.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    // MARK: Confetti
    func triggerConfetti() {
        withAnimation {
            showConfetti = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) {
            withAnimation {
                self.showConfetti = false
            }
        }
    }
    
    // MARK: Next Round
    func nextRound() {
        if currentIndex + 1 >= totalRounds {
            showSummary = true
            saveScore()
        } else {
            currentIndex += 1
            userAnswer = ""
            isAnswerSubmitted = false
            lastAnswerCorrect = nil
<<<<<<< HEAD
            startTimer()
=======
>>>>>>> origin/main
        }
    }
    
    // MARK: Restart
    func restartGame() {
<<<<<<< HEAD
        stopTimer()
=======
>>>>>>> origin/main
        currentIndex = 0
        userAnswer = ""
        score = 0
        isAnswerSubmitted = false
        isCheckingAnswer = false
        lastAnswerCorrect = nil
        showSummary = false
<<<<<<< HEAD
        results.removeAll()
        loadQuestions()
    }

    // MARK: Save Score
    func saveScore() {
        guard let userId = AuthService.shared.getUserId() else { return }
        
        Task {
            do {
                let profile = try? await AuthService.shared.getUserProfile()
                let username = profile?.username ?? profile?.email ?? "Player"
                
                let correctCount = results.filter { $0.isCorrect }.count
                let totalTimeTaken = results.reduce(0.0) { $0 + Double(30 - $1.timeRemaining) }
                let totalTimeBonus = results.reduce(0) { acc, res in
                    let timeRatio = Double(res.timeRemaining) / 30.0
                    return acc + Int(50.0 * timeRatio)
                }
                
                let difficultyMultiplier: Double
                switch selectedDifficulty {
                case "Easy": difficultyMultiplier = 1.0
                case "Medium": difficultyMultiplier = 1.5
                case "Hard": difficultyMultiplier = 2.0
                case "Expert": difficultyMultiplier = 2.5
                default: difficultyMultiplier = 1.0
                }
                
                let submission = ScoreSubmission(
                    userId: userId,
                    username: username,
                    gameMode: "emoji-movie",
                    totalScore: score,
                    difficulty: selectedDifficulty,
                    baseScore: correctCount * 100,
                    difficultyMultiplier: difficultyMultiplier,
                    timeBonus: totalTimeBonus,
                    timeTaken: totalTimeTaken,
                    correctAnswers: correctCount,
                    totalQuestions: questions.count
                )
                
                _ = try await EmojiMovieAPI.shared.submitScore(submission)
                print("✅ Score submitted successfully")
                
            } catch {
                print("❌ Failed to submit score: \(error)")
            }
        }
    }
    
    deinit {
        stopTimer()
=======
        results.removeAll()       
        loadQuestions()
    }

    
    // MARK: Save Score (DB later)
    func saveScore() {
        // TODO: Save score to DB
        print("Saving score \(score)/\(totalRounds)")
>>>>>>> origin/main
    }
}
