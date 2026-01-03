//
//  VisualQuizViewModel.swift
//  MOVIQ
//
//  Updated by ChatGPT
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class VisualQuizViewModel: ObservableObject {
    
    // MARK: - Quiz State
    @Published var usedMovieIDs: Set<Int> = []
    @Published var totalRounds: Int = 10
    @Published var isQuizFinished = false
    
    @Published var currentQuestion: VisualQuizQuestion?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    @Published var selectedAnswer: String?
    @Published var isCorrect: Bool?
    @Published var isAnswerSubmitted = false
    @Published var isCheckingAnswer = false 
    @Published var showConfetti = false
    
    @Published var score = 0 
    @Published var correctCount = 0 
    @Published var currentIndex = 0
    
    // Settings
    @Published var selectedCategory: String = "All"
    @Published var selectedProducer: String = "All"
    
    // Timer
    @Published var timeRemaining = 30
    private var timerCancellable: AnyCancellable?
    
    private let service = TMDbService.shared
    
    // Mappings
    private let genreMap: [String: Int] = [
        "Action": 28, "Comedy": 35, "Animation": 16, "Sci-Fi": 878, "Horror": 27
    ]
    
    private let producerMap: [String: Int] = [
        "Disney": 2, "Marvel": 420, "Pixar": 3, "Warner Bros": 174, "Universal": 33
    ]
    
    // MARK: - Init
    
    init(rounds: Int = 5, category: String = "All", producer: String = "All") {
        self.totalRounds = rounds
        self.selectedCategory = category
        self.selectedProducer = producer
    }
    
    // MARK: - Game Logic
    
    func startTimer() {
        stopTimer()
        timeRemaining = 30
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                if self.timeRemaining > 0 {
                    self.timeRemaining -= 1
                } else {
                    self.stopTimer()
                    if !self.isAnswerSubmitted {
                        self.submitAnswer("") // Time's up
                    }
                }
            }
    }
    
    func stopTimer() {
        timerCancellable?.cancel()
        timerCancellable = nil
    }
    
    func loadNewQuestion() async {
        isLoading = true
        errorMessage = nil
        selectedAnswer = nil
        isCorrect = nil
        isAnswerSubmitted = false
        isCheckingAnswer = false
        showConfetti = false
        
        do {
            let gId = genreMap[selectedCategory]
            let cId = producerMap[selectedProducer]
            
            let question = try await service.generateVisualQuizQuestion(
                excluding: usedMovieIDs,
                genreId: gId,
                companyId: cId
            )
            
            self.currentQuestion = question
            usedMovieIDs.insert(question.correctMovieID)
            
            isLoading = false
            startTimer()
            
        } catch {
            print("❌ TMDB ERROR:", error.localizedDescription)
            await fallbackQuestion()
            isLoading = false
            startTimer()
        }
    }
    
    func fallbackQuestion() async {
        self.currentQuestion = VisualQuizQuestion(
            imageURL: URL(string: "https://image.tmdb.org/t/p/w500//6Lw54zxm6BAEKJeGlabyzzR5Juu.jpg")!,
            correctTitle: "The Mandalorian",
            options: ["The Mandalorian", "Avatar", "Halo", "The Witcher"],
            correctMovieID: -999
        )
    }

    func submitAnswer(_ answer: String) {
        guard !isAnswerSubmitted else { return }
        
        stopTimer()
        isAnswerSubmitted = true
        isCheckingAnswer = true // UI State
        selectedAnswer = answer
        
        let correct = (answer == currentQuestion?.correctTitle)
        isCorrect = correct
        
        if correct {
            let bonus = Int((Double(timeRemaining) / 30.0) * 50.0)
            score += 100 + bonus
            correctCount += 1
            showConfetti = true // Trigger UI Effect
        }
        
        isCheckingAnswer = false // Done checking
        
        // Auto-advance managed by View (delay) or we can do it here.
        // Android does "delay in LaunchedEffect" in View. iOS View works differently.
        // The View tracks `isAnswerSubmitted` and triggers the animation. 
        // Then the View calls `nextRound`.
    }
    
    // MARK: - Gamification
    @Published var gamificationResult: GamificationGameResult? = nil
    @Published var results: [EmojiMovieAnswerResult] = [] // Reusing this model if convenient, or ignore
    
    func submitFinalScore() {
        guard let userId = AuthService.shared.getUserId() else { return }
        
        let submission = ScoreSubmission(
            userId: userId,
            username: "Player",
            gameMode: "visual-quiz",
            totalScore: score,
            difficulty: "Medium",
            baseScore: score,
            difficultyMultiplier: 1.0,
            timeBonus: 0,
            timeTaken: 0.0,
            correctAnswers: correctCount,
            totalQuestions: totalRounds
        )
        
        Task {
            do {
                let response = try await ScoreService.shared.submitScore(submission: submission)
                self.gamificationResult = response.gamification
                print("✅ Score submitted! XP: \(response.gamification?.xpGained ?? 0)")
            } catch {
                print("❌ Failed to submit score: \(error)")
            }
        }
    }
    
    // MARK: - Next Question
    
    func nextRound() {
        if currentIndex + 1 >= totalRounds {
            showConfetti = false // Reset confetti before showing summary
            isQuizFinished = true
            submitFinalScore()
            return
        }
        
        currentIndex += 1
        Task {
            await loadNewQuestion()
        }
    }
    
    func restartGame() {
        score = 0
        correctCount = 0
        currentIndex = 0
        usedMovieIDs.removeAll()
        isQuizFinished = false
        gamificationResult = nil
        Task {
            await loadNewQuestion()
        }
    }
}
