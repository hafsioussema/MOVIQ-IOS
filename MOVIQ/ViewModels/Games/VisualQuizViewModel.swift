//
//  VisualQuizViewModel.swift
//  MOVIQ
//
//  Updated by ChatGPT
//

import Foundation
import SwiftUI

@MainActor
final class VisualQuizViewModel: ObservableObject {
    
    // MARK: - Quiz State
    @Published var usedMovieIDs: Set<Int> = []
    @Published var maxQuestions: Int = 10
    @Published var isQuizFinished = false
    
    @Published var currentQuestion: VisualQuizQuestion?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    @Published var selectedAnswer: String?
    @Published var isCorrect: Bool?
    
    @Published var score = 0 // Points (e.g. 100 per question)
    @Published var correctCount = 0 // Number of correct answers (e.g. 8/10)
    @Published var questionIndex = 1
    
    private let service = TMDbService.shared
    
    // MARK: - Load New Question
    
    func loadNewQuestion() async {
        isLoading = true
        errorMessage = nil
        selectedAnswer = nil
        isCorrect = nil
        
        do {
            let question = try await service.generateVisualQuizQuestion(excluding: usedMovieIDs)
            self.currentQuestion = question
            
            // Track movie ID to prevent repeating the same movie twice
            usedMovieIDs.insert(question.correctMovieID)
            
        } catch {
            print("❌ TMDB ERROR:", error.localizedDescription)
            await fallbackQuestion()
        }
        
        isLoading = false
    }
    
    
    // MARK: - Fallback if TMDB fails (No internet / API issues)
    
    func fallbackQuestion() async {
        self.currentQuestion = VisualQuizQuestion(
            imageURL: URL(string: "https://image.tmdb.org/t/p/w500//6Lw54zxm6BAEKJeGlabyzzR5Juu.jpg")!,
            correctTitle: "The Mandalorian",
            options: ["The Mandalorian", "Avatar", "Halo", "The Witcher"],
            correctMovieID: -999
        )
    }

    // MARK: - Submit Answer (Auto-Advance)
    
    func submitAnswer(_ answer: String) {
        guard selectedAnswer == nil else { return }
        
        selectedAnswer = answer
        
        let correct = (answer == currentQuestion?.correctTitle)
        isCorrect = correct
        
        if correct {
            score += 100 // 100 points per correct answer
            correctCount += 1
        }
        
        // Auto-advance after delay
        Task {
            try? await Task.sleep(nanoseconds: 1_500_000_000) // 1.5 seconds
            await nextQuestion()
        }
    }
    
    // MARK: - Gamification
    @Published var gamificationResult: GamificationGameResult? = nil
    
    func submitFinalScore() {
        guard let userId = AuthService.shared.getUserId() else { return }
        
        let difficultyMultiplier = 1.0
        
        let submission = ScoreSubmission(
            userId: userId,
            username: "Player",
            gameMode: "visual-quiz",
            totalScore: score, // Actual points (e.g. 800)
            difficulty: "Medium",
            baseScore: score,
            difficultyMultiplier: difficultyMultiplier,
            timeBonus: 0,
            timeTaken: 0.0,
            correctAnswers: correctCount, // 8/10
            totalQuestions: maxQuestions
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
    
    func nextQuestion() async {
        if questionIndex >= maxQuestions {
            isQuizFinished = true
            submitFinalScore()
            return
        }
        
        questionIndex += 1
        await loadNewQuestion()
    }
    
    // MARK: - Reset Quiz
    
    func resetQuiz() async {
        score = 0
        correctCount = 0
        questionIndex = 1
        usedMovieIDs.removeAll()
        isQuizFinished = false
        gamificationResult = nil
        await loadNewQuestion()
    }
}
