import SwiftUI
import Foundation
import Combine

// MARK: - Data Models
struct OnlineMatchQuestion {
    let emojis: String
    let answer: String
}

struct OnlinePlayerAnswer {
    let round: Int
    let answer: String
    let isCorrect: Bool
    let timestamp: Date
}

// MARK: - ViewModel
class OnlineMultiplayerViewModel: ObservableObject {
    
    // MARK: - Match State
    @Published var matchId: String? = nil
    @Published var joinCode: String? = nil // Added for Private Games
    @Published var matchStatus: String = "idle" // idle, searching, waiting, active, finished
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var showFriendsDialog: Bool = false // Added to persist overlay state
    
    // MARK: - Players
    @Published var player1Id: String = ""
    @Published var player1Name: String = ""
    @Published var player1Score: Int = 0
    @Published var player2Id: String? = nil
    @Published var player2Name: String? = nil
    @Published var player2Score: Int = 0
    @Published var myPlayerId: String = ""
    @Published var myPlayerName: String = ""
    @Published var isPlayer1: Bool = true
    
    // MARK: - Game State
    @Published var questions: [OnlineMatchQuestion] = []
    @Published var currentRound: Int = 0
    @Published var totalRounds: Int = 5
    @Published var userAnswer: String = ""
    @Published var isSubmitting: Bool = false
    
    @Published var myAnswers: [OnlinePlayerAnswer] = []
    @Published var opponentAnswers: [OnlinePlayerAnswer] = []
    
    @Published var winnerId: String? = nil
    @Published var showResults: Bool = false
    
    // MARK: - Timer
    @Published var timeRemaining: Int = 30
    private var timer: AnyCancellable?
    
    // MARK: - Settings
    let roundsOptions = [5, 10, 15, 20]
    @Published var selectedRounds: Int = 5
    
    let difficulties = ["Easy", "Medium", "Hard"]
    @Published var selectedDifficulty: String = "Easy"
    
    let categories = ["All", "Action", "Comedy", "Animation", "Sci-Fi", "Horror"]
    @Published var selectedCategory: String = "All"
    
    // MARK: - Polling Timer
    private var statusPollTimer: Timer?
    
    // MARK: - Find Match
    func findMatch(isPrivate: Bool = false) {
        guard let userId = AuthService.shared.getUserId() else {
            errorMessage = "Please log in to play online"
            return
        }
        
        matchStatus = "searching"
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                // Get user profile for username
                let profile = try await AuthService.shared.getUserProfile()
                let userName = profile.username ?? profile.email ?? "Player"
                
                await MainActor.run {
                    self.myPlayerId = userId
                    self.myPlayerName = userName
                }
                
                let response = try await OnlineMultiplayerAPI.shared.findOrCreateMatch(
                    userId: userId,
                    userName: userName,
                    difficulty: selectedDifficulty,
                    category: selectedCategory,
                    rounds: selectedRounds,
                    isPrivate: isPrivate
                )
                
                await MainActor.run {
                    self.handleMatchResponse(response, userId: userId)
                }
            } catch {
                print("❌ ERROR finding match: \(error)")
                await MainActor.run {
                    self.errorMessage = "Failed to find match. Please try again."
                    self.matchStatus = "idle"
                    self.isLoading = false
                }
            }
        }
    }
    
    // MARK: - Join Private Game
    func joinPrivateGame(code: String) {
        guard let userId = AuthService.shared.getUserId() else {
            errorMessage = "Please log in"
            return
        }
        
        matchStatus = "searching"
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let profile = try await AuthService.shared.getUserProfile()
                let userName = profile.username ?? profile.email ?? "Player"
                
                await MainActor.run {
                    self.myPlayerId = userId
                    self.myPlayerName = userName
                }
                
                let response = try await OnlineMultiplayerAPI.shared.joinPrivateMatch(
                    userId: userId,
                    userName: userName,
                    joinCode: code
                )
                
                await MainActor.run {
                    self.handleMatchResponse(response, userId: userId)
                }
                
            } catch {
                print("❌ ERROR joining match: \(error)")
                await MainActor.run {
                    self.errorMessage = "Invalid code or match not available"
                    self.matchStatus = "idle"
                    self.isLoading = false
                }
            }
        }
    }
    
    private func handleMatchResponse(_ response: MatchStatusResponse, userId: String) {
        self.matchId = response.matchId
        self.joinCode = response.joinCode
        self.player1Id = response.player1Id
        self.player1Name = response.player1Name
        self.player1Score = response.player1Score
        self.player2Id = response.player2Id
        self.player2Name = response.player2Name
        self.player2Score = response.player2Score
        self.currentRound = response.currentRound
        self.totalRounds = response.totalRounds
        self.isPlayer1 = (response.player1Id == userId)
        
        if response.status == "waiting" {
            self.matchStatus = "waiting"
            self.startPollingStatus()
        } else if response.status == "active" {
            self.matchStatus = "active"
            self.questions = response.questions.map { q in
                OnlineMatchQuestion(emojis: q.emojis, answer: q.answer)
            }
            self.stopPollingStatus()
            self.startTimer()
        }
        
        self.isLoading = false
    }
    
    // MARK: - Timer Logic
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
                    if !self.isSubmitting {
                        self.submitAnswer(isTimeout: true)
                    }
                }
            }
    }
    
    func stopTimer() {
        timer?.cancel()
        timer = nil
    }
    
    // MARK: - Poll Match Status
    func startPollingStatus() {
        stopPollingStatus()
        statusPollTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            Task {
                await self?.checkMatchStatus()
            }
        }
    }
    
    func stopPollingStatus() {
        statusPollTimer?.invalidate()
        statusPollTimer = nil
    }
    
    func checkMatchStatus() async {
        guard let matchId = matchId else { return }
        
        do {
            let response = try await OnlineMultiplayerAPI.shared.getMatchStatus(
                matchId: matchId,
                userId: myPlayerId
            )
            
            await MainActor.run {
                self.updateMatchState(from: response)
            }
        } catch {
            print("❌ ERROR checking match status: \(error)")
        }
    }
    
    private func updateMatchState(from response: MatchStatusResponse) {
        let oldRound = currentRound
        // let oldStatus = matchStatus
        
        matchStatus = response.status
        player1Score = response.player1Score
        player2Score = response.player2Score
        joinCode = response.joinCode ?? joinCode
        
        // Check for round change
        if response.currentRound > currentRound {
            currentRound = response.currentRound
            userAnswer = ""
            isSubmitting = false
            
            if response.status != "finished" {
                startTimer()
            }
        }
        
        winnerId = response.winnerId
        
        if response.status == "active" && questions.isEmpty {
            questions = response.questions.map { q in
                OnlineMatchQuestion(emojis: q.emojis, answer: q.answer)
            }
        }
        
        // Continue polling if match is active
        if response.status == "active" {
            startPollingStatus()
            
            // Start timer if round changed and we haven't answered yet
            // (Wait, logic above handles round change. But what if we join late?)
            let myAnswersList = isPlayer1 ? response.player1Answers : response.player2Answers
            let haveIAnswered = myAnswersList?.contains(where: { $0.round == response.currentRound }) ?? false
            
            if !haveIAnswered && currentRound < totalRounds {
                if timer == nil {
                    startTimer()
                }
            }
        }
        
        if let p2Id = response.player2Id {
            player2Id = p2Id
        }
        if let p2Name = response.player2Name {
            player2Name = p2Name
        }
        
        // Update answers
        if let p1Answers = response.player1Answers {
            if isPlayer1 {
                myAnswers = p1Answers.map { OnlinePlayerAnswer(round: $0.round, answer: $0.answer, isCorrect: $0.isCorrect, timestamp: Date()) }
            } else {
                opponentAnswers = p1Answers.map { OnlinePlayerAnswer(round: $0.round, answer: $0.answer, isCorrect: $0.isCorrect, timestamp: Date()) }
            }
        }
        
        if let p2Answers = response.player2Answers {
            if isPlayer1 {
                opponentAnswers = p2Answers.map { OnlinePlayerAnswer(round: $0.round, answer: $0.answer, isCorrect: $0.isCorrect, timestamp: Date()) }
            } else {
                myAnswers = p2Answers.map { OnlinePlayerAnswer(round: $0.round, answer: $0.answer, isCorrect: $0.isCorrect, timestamp: Date()) }
            }
        }
        
        if response.status == "finished" {
            stopPollingStatus()
            stopTimer()
            showResults = true
            saveScore() // Add this
        }
    }
    
    // MARK: - Submit Answer
    func submitAnswer(isTimeout: Bool = false) {
        guard let matchId = matchId,
              (!userAnswer.isEmpty || isTimeout),
              !isSubmitting,
              currentRound < questions.count else {
            return
        }
        
        isSubmitting = true
        stopTimer()
        
        let submittedRound = currentRound
        let remainingTime = timeRemaining
        let answerToSend = isTimeout ? "" : userAnswer.trimmingCharacters(in: .whitespacesAndNewlines)
        
        Task {
            do {
                let response = try await OnlineMultiplayerAPI.shared.submitAnswer(
                    userId: myPlayerId,
                    matchId: matchId,
                    answer: answerToSend,
                    round: submittedRound,
                    timeRemaining: remainingTime
                )
                
                await MainActor.run {
                    // Add to my answers
                    let answer = OnlinePlayerAnswer(
                        round: submittedRound,
                        answer: answerToSend.isEmpty ? "(Time's up)" : answerToSend,
                        isCorrect: response.isCorrect,
                        timestamp: Date()
                    )
                    self.myAnswers.append(answer)
                    
                    self.player1Score = response.player1Score
                    self.player2Score = response.player2Score
                    
                    // Check if round advanced immediately
                    if response.currentRound > submittedRound {
                        self.currentRound = response.currentRound
                        self.userAnswer = ""
                        self.isSubmitting = false
                        self.startTimer()
                    } else {
                        // Wait for opponent
                        self.isSubmitting = false
                        self.startPollingStatus()
                    }
                    
                    if response.matchFinished {
                        self.winnerId = response.winnerId
                        self.matchStatus = "finished"
                        self.showResults = true
                        self.stopPollingStatus()
                        self.stopTimer()
                        self.saveScore()
                    }
                }
            } catch {
                print("❌ ERROR submitting answer: \(error)")
                await MainActor.run {
                    self.isSubmitting = false
                    self.errorMessage = "Failed to submit answer. Please try again."
                    // Restart timer if failed? Or just let it be.
                }
            }
        }
    }
    
    // MARK: - Gamification State
    @Published var gamificationResult: GamificationGameResult? = nil
    
    // ... Previous code ...

    // MARK: - Save Score (Gamification)
    private func saveScore() {
        guard let userId = AuthService.shared.getUserId() else { return }
        
        Task {
            do {
                let profile = try? await AuthService.shared.getUserProfile()
                let username = profile?.username ?? profile?.email ?? "Player"
                
                // Calculate correct answers (based on my answers)
                let correctCount = myAnswers.filter { $0.isCorrect }.count
                let score = isPlayer1 ? player1Score : player2Score
                
                // Calculate multiplier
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
                    gameMode: "online-multiplayer", // Adjust if needed
                    totalScore: score,
                    difficulty: selectedDifficulty,
                    baseScore: score, // Using total score as base for simplicity in MP
                    difficultyMultiplier: difficultyMultiplier,
                    timeBonus: 0, // Calculated in score already? Or add extra?
                    timeTaken: 0, // Could calculate total time
                    correctAnswers: correctCount,
                    totalQuestions: totalRounds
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
    
    // MARK: - Cancel Match
    func cancelMatch() {
        guard let matchId = matchId else { return }
        
        stopPollingStatus()
        stopTimer()
        
        Task {
            do {
                try await OnlineMultiplayerAPI.shared.cancelMatch(
                    matchId: matchId,
                    userId: myPlayerId
                )
            } catch {
                print("❌ ERROR canceling match: \(error)")
            }
        }
        
        reset()
    }
    
    // MARK: - Reset
    func reset() {
        stopPollingStatus()
        stopTimer()
        matchId = nil
        joinCode = nil
        matchStatus = "idle"
        isLoading = false
        errorMessage = nil
        player1Id = ""
        player1Name = ""
        player1Score = 0
        player2Id = nil
        player2Name = nil
        player2Score = 0
        questions = []
        currentRound = 0
        userAnswer = ""
        isSubmitting = false
        myAnswers = []
        opponentAnswers = []
        winnerId = nil
        showResults = false
        timeRemaining = 30
    }
    
    deinit {
        stopPollingStatus()
        stopTimer()
    }
}
