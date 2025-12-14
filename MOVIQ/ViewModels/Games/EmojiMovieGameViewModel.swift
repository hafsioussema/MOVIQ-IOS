import SwiftUI
import Combine

// result saver
struct EmojiMovieAnswerResult: Identifiable {
    let id = UUID()
    let question: EmojiMovieQuestion
    let userAnswer: String
    let isCorrect: Bool
    let score: Int
    let timeRemaining: Int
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
    
    // Timer
    @Published var timeRemaining: Int = 30
    private var timer: AnyCancellable?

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
    
    // MARK: Gamification State
    @Published var gamificationResult: GamificationGameResult? = nil

    // ... (rest of code)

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
                    self.resetGameState()
                }
                
            } catch {
                print("❌ ERROR in loadQuestions: \(error)")
                
                var shouldUseBackup = false
                
                if let apiError = error as? APIError {
                    switch apiError {
                    case .httpError, .networkError:
                        // Fallback on both Server Errors (Gemini/Backend) AND Network Errors (Offline/Unreachable)
                        shouldUseBackup = true
                    default:
                        shouldUseBackup = false
                    }
                } else {
                    // Fallback for generic errors too (e.g. decoding)
                    shouldUseBackup = true
                }
                
                if shouldUseBackup {
                    print("⚠️ Connection/API Error: Loading BACKUP data.")
                    await MainActor.run {
                        let backup = EmojiMovieBackupData.questions.shuffled().prefix(totalRounds)
                        self.questions = backup.map { dto in
                            EmojiMovieQuestion(emojis: dto.emojis, answer: dto.answer)
                        }
                        self.resetGameState()
                    }
                } else {
                    print("❌ Critical Error: Unable to load questions.")
                    await MainActor.run {
                        self.isLoading = false
                        self.questions = []
                    }
                }
            }
        }
    }
    
    private func resetGameState() {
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
        self.gamificationResult = nil
        
        if !self.questions.isEmpty {
            self.startTimer()
        }
    }
    
    // ...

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
                
                // Use ScoreService to get Gamification Result
                let response = try await ScoreService.shared.submitScore(submission: submission)
                
                await MainActor.run {
                    self.gamificationResult = response.gamification
                    print("✅ Score submitted! XP Gained: \(response.gamification?.xpGained ?? 0)")
                }
                
            } catch {
                print("❌ Failed to submit score: \(error)")
            }
        }
    }
    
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
    
    // MARK: Submit Answer
    func submitAnswer() {
        print("🔥 SUBMIT CLICKED — userAnswer=\(userAnswer), index=\(currentIndex)")
        
        // Allow empty answer if it's a timeout (timeRemaining == 0)
        if userAnswer.isEmpty && timeRemaining > 0 {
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
                        print("⚠️ Using LOCAL FUZZY FALLBACK")
                        
                        // Fallback: Levenshtein Distance for offline play
                        let distance = self.levenshtein(a: normalizedUser, b: normalizedAnswer)
                        let maxLength = max(normalizedUser.count, normalizedAnswer.count)
                        let similarity = 1.0 - (Double(distance) / Double(maxLength))
                        
                        print("📊 Local Similarity: \(similarity) (Dist: \(distance))")
                        
                        // Allow 80% similarity or max 2 typos for short words
                        if similarity >= 0.8 {
                            isCorrect = true
                        } else if distance <= 2 && normalizedAnswer.count > 3 {
                            isCorrect = true
                        } else {
                            isCorrect = false
                        }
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

    // Normalize strings for comparison (fallback)
    func normalize(_ text: String) -> String {
        text.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    // Levenshtein Distance Algorithm
    func levenshtein(a: String, b: String) -> Int {
        let a = Array(a)
        let b = Array(b)
        let m = a.count
        let n = b.count
        
        var d = [[Int]](repeating: [Int](repeating: 0, count: n + 1), count: m + 1)
        
        for i in 0...m { d[i][0] = i }
        for j in 0...n { d[0][j] = j }
        
        for i in 1...m {
            for j in 1...n {
                let cost = (a[i - 1] == b[j - 1]) ? 0 : 1
                d[i][j] = min(
                    d[i - 1][j] + 1,      // deletion
                    d[i][j - 1] + 1,      // insertion
                    d[i - 1][j - 1] + cost // substitution
                )
            }
        }
        
        return d[m][n]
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
            startTimer()
        }
    }
    
    // MARK: Restart
    func restartGame() {
        stopTimer()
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


    
    deinit {
        stopTimer()
    }
}
