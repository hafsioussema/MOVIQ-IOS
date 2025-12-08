//
//  OnlineMultiplayerAPI.swift
//  MOVIQ
//

import Foundation

// MARK: - DTOs
struct CreateMatchRequest: Codable {
    let userId: String
    let userName: String
    let difficulty: String
    let category: String
    let rounds: Int
}

struct MatchStatusResponse: Codable {
    let matchId: String
    let status: String // "waiting" | "active" | "finished"
    let player1Id: String
    let player1Name: String
    let player1Score: Int
    let player2Id: String?
    let player2Name: String?
    let player2Score: Int
    let currentRound: Int
    let totalRounds: Int
    let questions: [EmojiPuzzleDto]
    let player1Answers: [PlayerAnswer]?
    let player2Answers: [PlayerAnswer]?
    let winnerId: String?
}

struct PlayerAnswer: Codable {
    let round: Int
    let answer: String
    let isCorrect: Bool
    let timestamp: String
}

struct SubmitAnswerRequest: Codable {
    let userId: String
    let matchId: String
    let answer: String
    let round: Int
    let timeRemaining: Int
}

struct SubmitAnswerResponse: Codable {
    let isCorrect: Bool
    let matchFinished: Bool
    let winnerId: String?
    let player1Score: Int
    let player2Score: Int
    let currentRound: Int
}

// MARK: - API Service
class OnlineMultiplayerAPI {
    static let shared = OnlineMultiplayerAPI()
    private var baseURL: String {
        APIService.shared.baseURL
    }
    
    private init() {}
    
    // MARK: - Find or Create Match
    func findOrCreateMatch(
        userId: String,
        userName: String,
        difficulty: String,
        category: String,
        rounds: Int
    ) async throws -> MatchStatusResponse {
        
        print("\n==============================")
        print("➡️ API CALL: /online-match/find-or-create")
        print("➡️ Sending: userId=\(userId), difficulty=\(difficulty), category=\(category), rounds=\(rounds)")
        print("==============================\n")
        
        guard let url = URL(string: "\(baseURL)/online-match/find-or-create") else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Add auth token
        if let token = AuthService.shared.getToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        let payload = CreateMatchRequest(
            userId: userId,
            userName: userName,
            difficulty: difficulty,
            category: category,
            rounds: rounds
        )
        
        request.httpBody = try JSONEncoder().encode(payload)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.networkError(NSError(domain: "", code: -1))
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.httpError(httpResponse.statusCode)
        }
        
        let jsonString = String(data: data, encoding: .utf8) ?? ""
        print("⬅️ MATCH CREATED/JOINED:\n\(jsonString)\n")
        
        let decoder = JSONDecoder()
        return try decoder.decode(MatchStatusResponse.self, from: data)
    }
    
    // MARK: - Get Match Status
    func getMatchStatus(matchId: String, userId: String) async throws -> MatchStatusResponse {
        
        guard let url = URL(string: "\(baseURL)/online-match/status/\(matchId)/\(userId)") else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        
        // Add auth token
        if let token = AuthService.shared.getToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.networkError(NSError(domain: "", code: -1))
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.httpError(httpResponse.statusCode)
        }
        
        let decoder = JSONDecoder()
        return try decoder.decode(MatchStatusResponse.self, from: data)
    }
    
    // MARK: - Submit Answer
    func submitAnswer(
        userId: String,
        matchId: String,
        answer: String,
        round: Int,
        timeRemaining: Int
    ) async throws -> SubmitAnswerResponse {
        
        print("\n==============================")
        print("➡️ API CALL: /online-match/submit-answer")
        print("➡️ Sending: userId=\(userId), matchId=\(matchId), answer=\(answer), round=\(round), time=\(timeRemaining)")
        print("==============================")
        
        guard let url = URL(string: "\(baseURL)/online-match/submit-answer") else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Add auth token
        if let token = AuthService.shared.getToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        let payload = SubmitAnswerRequest(
            userId: userId,
            matchId: matchId,
            answer: answer,
            round: round,
            timeRemaining: timeRemaining
        )
        
        request.httpBody = try JSONEncoder().encode(payload)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.networkError(NSError(domain: "", code: -1))
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.httpError(httpResponse.statusCode)
        }
        
        let jsonString = String(data: data, encoding: .utf8) ?? ""
        print("⬅️ ANSWER SUBMITTED:\n\(jsonString)")
        
        let decoder = JSONDecoder()
        return try decoder.decode(SubmitAnswerResponse.self, from: data)
    }
    
    // MARK: - Cancel Match
    func cancelMatch(matchId: String, userId: String) async throws {
        guard let url = URL(string: "\(baseURL)/online-match/cancel") else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Add auth token
        if let token = AuthService.shared.getToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        let payload: [String: Any] = [
            "matchId": matchId,
            "userId": userId
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: payload)
        
        let (_, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.networkError(NSError(domain: "", code: -1))
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.httpError(httpResponse.statusCode)
        }
    }
}

