import SwiftUI
import Foundation

// MARK: - Data Models
struct LocalAnswerResult: Identifiable {
    let id = UUID()
    let playerName: String
    let roundIndex: Int
    let question: EmojiMovieQuestion
    let userAnswer: String
    let isCorrect: Bool
}

// MARK: - ViewModel
class LocalMultiplayerViewModel: ObservableObject {
    
    // MARK: - Players
    @Published var players: [String] = []
    @Published var playerError: String? = nil
    
    func addPlayer(name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmed.isEmpty {
            playerError = "Name cannot be empty"
            return
        }
        
        if players.contains(where: { $0.lowercased() == trimmed.lowercased() }) {
            playerError = "This name already exists"
            return
        }
        
        players.append(trimmed)
        playerError = nil
    }
    
    func removePlayer(name: String) {
        players.removeAll { $0 == name }
    }
    
    func clearPlayers() {
        players.removeAll()
        playerError = nil
    }
    
    // MARK: - Settings
    let roundsOptions = [5, 10, 15, 20]
    @Published var selectedRounds: Int = 5
    
    let difficulties = ["Easy", "Medium", "Hard"]
    @Published var selectedDifficulty: String = "Easy"
    
    let categories = ["All", "Action", "Comedy", "Animation", "Sci-Fi", "Horror"]
    @Published var selectedCategory: String = "All"
    
    // MARK: - Game State
    @Published var questions: [EmojiMovieQuestion] = []
    @Published var isLoading: Bool = false
    @Published var isSubmitting: Bool = false
    
    @Published var currentRoundIndex: Int = 0
    @Published var currentPlayerIndex: Int = 0
    @Published var userAnswer: String = ""
    @Published var showSummary: Bool = false
    
    @Published var scores: [String: Int] = [:]
    @Published var history: [LocalAnswerResult] = []
    
    // MARK: - Start Game
    func startLocalGame() {
        if players.isEmpty || selectedRounds <= 0 {
            return
        }
        
        print("🔥 VM → startLocalGame()")
        print("🔧 Settings: rounds=\(selectedRounds), diff=\(selectedDifficulty), cat=\(selectedCategory)")
        
        isLoading = true
        showSummary = false
        currentRoundIndex = 0
        currentPlayerIndex = 0
        userAnswer = ""
        history = []
        scores = Dictionary(uniqueKeysWithValues: players.map { ($0, 0) })
        
        Task {
            do {
                let response = try await EmojiMovieAPI.shared.generateQuestions(
                    rounds: selectedRounds,
                    difficulty: selectedDifficulty,
                    category: selectedCategory
                )
                
                print("🧩 QUESTIONS RECEIVED: \(response.count)")
                response.enumerated().forEach { i, q in
                    print("  → [\(i)] \(q.emojis) = \(q.answer)")
                }
                
                await MainActor.run {
                    self.questions = response.map { dto in
                        EmojiMovieQuestion(emojis: dto.emojis, answer: dto.answer)
                    }
                    self.isLoading = false
                }
            } catch {
                print("❌ ERROR loading questions: \(error)")
                await MainActor.run {
                    self.questions = []
                    self.isLoading = false
                }
            }
        }
    }
    
    // MARK: - Submit Answer
    func submitAnswerAndNext() {
        guard currentRoundIndex < questions.count,
              currentPlayerIndex < players.count else {
            return
        }
        
        let question = questions[currentRoundIndex]
        let player = players[currentPlayerIndex]
        let answer = userAnswer.trimmingCharacters(in: .whitespacesAndNewlines)
        
        print("🚀 SUBMIT → player=\(player), answer=\(answer)")
        
        isSubmitting = true
        
        Task {
            do {
                let isCorrect: Bool
                
                if !answer.isEmpty {
                    let response = try await EmojiMovieAPI.shared.validateAnswer(
                        userAnswer: answer,
                        correctAnswer: question.answer
                    )
                    
                    print("🔎 Validation → similarity=\(response.similarity), correct=\(response.correct)")
                    
                    isCorrect = response.similarity >= 0.75 || response.correct
                } else {
                    isCorrect = false
                }
                
                await MainActor.run {
                    // Save history
                    let result = LocalAnswerResult(
                        playerName: player,
                        roundIndex: self.currentRoundIndex,
                        question: question,
                        userAnswer: answer,
                        isCorrect: isCorrect
                    )
                    self.history.append(result)
                    
                    // Update score
                    if isCorrect {
                        self.scores[player] = (self.scores[player] ?? 0) + 1
                    }
                    
                    self.userAnswer = ""
                    self.advanceTurn()
                    self.isSubmitting = false
                }
            } catch {
                print("❌ ERROR validating answer: \(error)")
                
                await MainActor.run {
                    let result = LocalAnswerResult(
                        playerName: player,
                        roundIndex: self.currentRoundIndex,
                        question: question,
                        userAnswer: answer,
                        isCorrect: false
                    )
                    self.history.append(result)
                    self.userAnswer = ""
                    self.advanceTurn()
                    self.isSubmitting = false
                }
            }
        }
    }
    
    // MARK: - Turn Logic
    private func advanceTurn() {
        if currentPlayerIndex < players.count - 1 {
            currentPlayerIndex += 1
        } else {
            if currentRoundIndex < selectedRounds - 1 {
                currentRoundIndex += 1
                currentPlayerIndex = 0
            } else {
                print("🏁 Game finished — showing summary")
                showSummary = true
            }
        }
    }
    
    // MARK: - Reset Game State
    func resetGameState() {
        questions = []
        isLoading = false
        isSubmitting = false
        currentRoundIndex = 0
        currentPlayerIndex = 0
        userAnswer = ""
        showSummary = false
        scores = [:]
        history = []
    }
}

