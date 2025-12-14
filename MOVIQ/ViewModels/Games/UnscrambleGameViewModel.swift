import SwiftUI
import Combine

// MARK: - Letter Tile Model
struct LetterTile: Identifiable {
    let id = UUID()
    let letter: String
    let originalIndex: Int
    var isUsed: Bool = false
}

class UnscrambleGameViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var questions: [UnscrambleQuestion] = []
    @Published var currentIndex: Int = 0
    @Published var score: Int = 0
    @Published var isLoading: Bool = false
    @Published var gameFinished: Bool = false
    @Published var feedbackMessage: String? = nil
    @Published var isCorrect: Bool = false
    
    // MARK: - Tile-based State
    @Published var availableLetters: [LetterTile] = []
    @Published var answerSlots: [String?] = []
    @Published var selectedTileIndices: Set<Int> = []
    
    // MARK: - Computed Properties
    var currentQuestion: UnscrambleQuestion? {
        guard questions.indices.contains(currentIndex) else { return nil }
        return questions[currentIndex]
    }
    
    var totalQuestions: Int {
        questions.count
    }
    
    var isAnswerComplete: Bool {
        answerSlots.allSatisfy { $0 != nil }
    }
    
    var currentAnswer: String {
        answerSlots.compactMap { $0 }.joined().replacingOccurrences(of: " ", with: "")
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
                self.score = 0
                self.gameFinished = false
                self.gamificationResult = nil
                self.feedbackMessage = nil
                self.isLoading = false
                
                // Initialize tiles for first question
                initializeTilesForCurrentQuestion()
            } catch {
                print("Error loading questions: \(error)")
                self.isLoading = false
            }
        }
    }
    
    private func initializeTilesForCurrentQuestion() {
        guard let question = currentQuestion else { return }
        
        // Create letter tiles from available letters
        availableLetters = question.availableLetters.enumerated().map { index, letter in
            LetterTile(letter: letter, originalIndex: index, isUsed: false)
        }
        
        // Create answer slots including space markers for multi-word titles
        var slots: [String?] = []
        for char in question.correctTitle {
            if char == " " {
                slots.append(" ") // Space marker (non-editable)
            } else {
                slots.append(nil) // Empty slot for letter
            }
        }
        answerSlots = slots
        selectedTileIndices = []
    }
    
    func selectLetter(at tileIndex: Int) {
        guard tileIndex < availableLetters.count,
              !selectedTileIndices.contains(tileIndex) else { return }
        
        // Find the next empty slot (skip space markers)
        guard let nextEmptySlotIndex = answerSlots.firstIndex(where: { $0 == nil }) else { return }
        
        // Add letter to the slot
        answerSlots[nextEmptySlotIndex] = availableLetters[tileIndex].letter
        
        // Mark tile as used
        availableLetters[tileIndex].isUsed = true
        selectedTileIndices.insert(tileIndex)
    }
    
    func removeLetter(at slotIndex: Int) {
        guard slotIndex < answerSlots.count else { return }
        
        let letter = answerSlots[slotIndex]
        // Don't allow removing space markers or empty slots
        guard let letterToRemove = letter, letterToRemove != " " else { return }
        
        // Find the tile index that was used for this slot
        guard let tileIndex = availableLetters.firstIndex(where: {
            $0.letter == letterToRemove && $0.isUsed && selectedTileIndices.contains($0.originalIndex)
        }) else { return }
        
        // Remove letter from slot
        answerSlots[slotIndex] = nil
        
        // Shift remaining letters left (preserving space markers)
        var writeIndex = slotIndex
        for readIndex in (slotIndex + 1)..<answerSlots.count {
            if answerSlots[readIndex] != " ", let letter = answerSlots[readIndex] {
                // Find next empty slot
                while writeIndex < answerSlots.count && answerSlots[writeIndex] != nil {
                    writeIndex += 1
                }
                if writeIndex < answerSlots.count {
                    answerSlots[writeIndex] = letter
                    answerSlots[readIndex] = nil
                }
            }
        }
        
        // Mark tile as available again
        availableLetters[tileIndex].isUsed = false
        selectedTileIndices.remove(availableLetters[tileIndex].originalIndex)
    }
    
    func clearAnswer() {
        answerSlots = answerSlots.map { $0 == " " ? " " : nil }
        availableLetters = availableLetters.map {
            var tile = $0
            tile.isUsed = false
            return tile
        }
        selectedTileIndices = []
    }
    
    @MainActor
    func submitAnswer() {
        guard let question = currentQuestion else { return }
        
        let answer = currentAnswer
        
        // Local Validation (Robust)
        let normalizedUser = answer.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let normalizedCorrect = question.correctTitle.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        
        if normalizedUser == normalizedCorrect {
            // Correct locally
            self.score += 300
            self.feedbackMessage = "Correct! \(question.correctTitle)"
            self.isCorrect = true
        } else {
            // Fallback to API validation
            Task {
                do {
                    let result = try await UnscrambleTitleAPI.shared.validateAnswer(
                        userAnswer: answer,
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
                    self.feedbackMessage = "Incorrect. It was \(question.correctTitle)"
                    self.isCorrect = false
                }
            }
        }
    }
    
    @MainActor func nextQuestion() {
        if currentIndex < totalQuestions - 1 {
            currentIndex += 1
            feedbackMessage = nil
            isCorrect = false
            initializeTilesForCurrentQuestion()
        } else {
            gameFinished = true
            submitFinalScore()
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
        
        let difficultyMultiplier = 1.0
        let totalQuestions = questions.count
        let correctAnswers = score / 300
        
        let submission = ScoreSubmission(
            userId: userId,
            username: "Player",
            gameMode: "unscramble-title",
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
}
