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
    
    @Published var score = 0
    @Published var questionIndex = 1   // Start from question 1
    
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
    
    
    // MARK: - Select Answer
    
    func selectAnswer(_ answer: String) {
        guard selectedAnswer == nil else { return }
        
        selectedAnswer = answer
        
        let correct = (answer == currentQuestion?.correctTitle)
        isCorrect = correct
        
        if correct {
            score += 1
        }
    }
    
    
    // MARK: - Next Question
    
    func nextQuestion() async {
        // If the quiz reached its limit → finish
        if questionIndex >= maxQuestions {
            isQuizFinished = true
            return
        }
        
        questionIndex += 1
        await loadNewQuestion()
    }
    
    
    // MARK: - Reset Quiz
    
    func resetQuiz() async {
        score = 0
        questionIndex = 1
        usedMovieIDs.removeAll()
        isQuizFinished = false
        await loadNewQuestion()
    }
}
