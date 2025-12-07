//
//  EmojiMovieAPI.swift
//  MOVIQ
//
//  Created by Mac Mini 5 on 11/30/25.
//

import Foundation

// MARK: - DTOs
struct EmojiPuzzleDto: Codable {
    let emojis: String
    let answer: String
}

struct ValidationResponseDto: Codable {
    let correct: Bool
    let similarity: Double
}

// Wrapper for backend responses like: { "questions": [ ... ] }
struct EmojiQuestionWrapper: Codable {
    let questions: [EmojiPuzzleDto]?
}

<<<<<<< HEAD
struct ScoreSubmission: Codable {
    let userId: String
    let username: String
    let gameMode: String
    let totalScore: Int
    let difficulty: String
    let baseScore: Int
    let difficultyMultiplier: Double
    let timeBonus: Int
    let timeTaken: Double?
    let correctAnswers: Int
    let totalQuestions: Int
}

=======
>>>>>>> origin/main
// MARK: - API Service
class EmojiMovieAPI {
    static let shared = EmojiMovieAPI()
    private let baseURL = "http://localhost:3000"
    
    private init() {}
    
    // MARK: - Generate Questions
    func generateQuestions(
        rounds: Int,
        difficulty: String,
        category: String
    ) async throws -> [EmojiPuzzleDto] {
        
        print("\n==============================")
        print("➡️ API CALL: /emoji-game/generate")
        print("➡️ Sending: rounds=\(rounds), diff=\(difficulty), cat=\(category)")
        print("==============================\n")
        
        guard let url = URL(string: "\(baseURL)/emoji-game/generate") else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Add auth token if available
        if let token = AuthService.shared.getToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        let payload: [String: Any] = [
            "rounds": rounds,
            "difficulty": difficulty,
            "category": category
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: payload)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.networkError(NSError(domain: "", code: -1))
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.httpError(httpResponse.statusCode)
        }
        
        let jsonString = String(data: data, encoding: .utf8) ?? ""
        print("⬅️ RAW RESPONSE FROM BACKEND:\n\(jsonString)\n")
        
        // Handle possible backend format:
        // A) `[ { "emojis": "...", "answer": "..."} ]`
        // B) `{ "questions": [ ... ] }`
        
        do {
            // Try direct array first (solo mode format)
            let decoder = JSONDecoder()
            if let directArray = try? decoder.decode([EmojiPuzzleDto].self, from: data),
               !directArray.isEmpty {
                print("✅ Parsed \(directArray.count) questions (ARRAY MODE).")
                return directArray
            }
            
            // Try object wrapper
            if let wrapper = try? decoder.decode(EmojiQuestionWrapper.self, from: data),
               let questions = wrapper.questions,
               !questions.isEmpty {
                print("✅ Parsed \(questions.count) questions (WRAPPED MODE).")
                return questions
            }
            
            print("⚠️ Backend returned NO questions.")
            return []
            
        } catch {
            print("❌ JSON PARSE ERROR: \(error)")
            return []
        }
    }
    
    // MARK: - Validate Answer
    func validateAnswer(
        userAnswer: String,
        correctAnswer: String
    ) async throws -> ValidationResponseDto {
        
        print("\n==============================")
        print("➡️ API CALL: /emoji-game/validate")
        print("➡️ Sending: userAnswer=\(userAnswer), correctAnswer=\(correctAnswer)")
        print("==============================")
        
        guard let url = URL(string: "\(baseURL)/emoji-game/validate") else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Add auth token if available
        if let token = AuthService.shared.getToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        let payload: [String: Any] = [
            "userAnswer": userAnswer,
            "correctAnswer": correctAnswer
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: payload)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.networkError(NSError(domain: "", code: -1))
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.httpError(httpResponse.statusCode)
        }
        
        let jsonString = String(data: data, encoding: .utf8) ?? ""
        print("⬅️ VALIDATION RESPONSE RAW: \(jsonString)")
        
        do {
            let decoder = JSONDecoder()
            return try decoder.decode(ValidationResponseDto.self, from: data)
        } catch {
            print("❌ ERROR PARSING VALIDATION JSON: \(error)")
            return ValidationResponseDto(correct: false, similarity: 0.0)
        }
    }
<<<<<<< HEAD
    
    // MARK: - Submit Score
    func submitScore(_ submission: ScoreSubmission) async throws -> Bool {
        print("\n==============================")
        print("➡️ API CALL: /scores")
        print("➡️ Sending Score: \(submission.totalScore) for \(submission.username)")
        print("==============================\n")
        
        guard let url = URL(string: "\(baseURL)/scores") else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Add auth token if available
        if let token = AuthService.shared.getToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        request.httpBody = try JSONEncoder().encode(submission)
        
        let (_, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.networkError(NSError(domain: "", code: -1))
        }
        
        print("⬅️ SUBMIT SCORE STATUS: \(httpResponse.statusCode)")
        
        return (200...299).contains(httpResponse.statusCode)
    }
=======
>>>>>>> origin/main
}
