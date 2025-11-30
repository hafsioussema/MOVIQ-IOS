import SwiftUI


// result saver
struct EmojiMovieAnswerResult: Identifiable {
    let id = UUID()
    let question: EmojiMovieQuestion
    let userAnswer: String
    let isCorrect: Bool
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
  
    
    

    
    // MARK: Submit Answer
    func submitAnswer() {
        print("🔥 SUBMIT CLICKED — userAnswer=\(userAnswer), index=\(currentIndex)")
        
        guard !userAnswer.isEmpty else {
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
        }
    }
    
    // MARK: Restart
    func restartGame() {
        currentIndex = 0
        userAnswer = ""
        score = 0
        isAnswerSubmitted = false
        isCheckingAnswer = false
        lastAnswerCorrect = nil
        showSummary = false
        results.removeAll()       
        loadQuestions()
    }

    
    // MARK: Save Score (DB later)
    func saveScore() {
        // TODO: Save score to DB
        print("Saving score \(score)/\(totalRounds)")
    }
}
