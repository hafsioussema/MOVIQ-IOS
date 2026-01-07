import Foundation

// MARK: - Score Models
struct ScoreSubmission: Codable {
    let userId: String
    let username: String
    let gameMode: String
    let totalScore: Int
    let difficulty: String
    let baseScore: Int
    let difficultyMultiplier: Double
    let timeBonus: Int
    let timeTaken: Double
    let correctAnswers: Int
    let totalQuestions: Int
}

struct ScoreResponse: Codable {
    let id: String?
    let userId: String
    let gameMode: String
    let totalScore: Int
    let gamification: GamificationGameResult?
}

// MARK: - Leaderboard Models (matching Android)
struct LeaderboardEntryR: Codable, Identifiable {
    var id: String { userId }
    let rank: Int
    let userId: String
    let username: String
    let totalScore: Int
    let gamesPlayed: Int
    let bestScore: Int
    let lastPlayed: String
}

struct GameUserStats: Codable {
    let userId: String
    let username: String?
    let totalScore: Int
    let gamesPlayed: Int
    let averageScore: Int
    let bestScore: Int
    let totalCorrectAnswers: Int
    let totalQuestions: Int
    let accuracy: Int
}

struct UserRankResponse: Codable {
    let userId: String
    let rank: Int?
}

class ScoreService {

    static let shared = ScoreService()
    private init() {}
    
    private var baseURL: String {
        APIService.shared.baseURL
    }

    // Legacy method - kept for compatibility if needed, but prefer submitScore
    func saveScore(
        userId: String,
        score: Int,
        difficulty: String,
        totalQuestions: Int = 10,
        correctAnswers: Int = 0,
        completion: @escaping (Bool) -> Void
    ) {
        let submission = ScoreSubmission(
            userId: userId,
            username: "Player", // Default
            gameMode: "solo-quiz", // Changed from emoji-movie
            totalScore: score,
            difficulty: difficulty,
            baseScore: score,
            difficultyMultiplier: 1.0,
            timeBonus: 0,
            timeTaken: 0,
            correctAnswers: correctAnswers,
            totalQuestions: totalQuestions
        )
        
        Task {
            do {
                _ = try await submitScore(submission: submission)
                completion(true)
            } catch {
                print("❌ Score POST failed:", error)
                completion(false)
            }
        }
    }
    
    // MARK: - Core Score Submission
    func submitScore(submission: ScoreSubmission) async throws -> ScoreResponse {
        guard let url = URL(string: "\(baseURL)/scores") else {
            throw URLError(.badURL)
        }
        
        // Note: Android implementation doesn't strictly require token for some reason?
        // But we should send it if we have it to link correctly.
        // If your backend endpoint (POST /scores) is public/open, we can remove the token check.
        // Assuming it's protected or at least accepts it.
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        if let token = AuthService.shared.getAccessToken() {
            request.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        request.httpBody = try JSONSerialization.data(withJSONObject: [
            "userId": submission.userId,
            "username": submission.username,
            "gameMode": submission.gameMode,
            "totalScore": submission.totalScore,
            "difficulty": submission.difficulty,
            "baseScore": submission.baseScore,
            "difficultyMultiplier": submission.difficultyMultiplier,
            "timeBonus": submission.timeBonus,
            "timeTaken": submission.timeTaken,
            "correctAnswers": submission.correctAnswers,
            "totalQuestions": submission.totalQuestions
        ])
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
            if let str = String(data: data, encoding: .utf8) {
                print("❌ Backend Error: \(str)")
            }
            throw URLError(.badServerResponse)
        }
        
        return try JSONDecoder().decode(ScoreResponse.self, from: data)
    }
    
    // MARK: - Leaderboard
    func getLeaderboard(gameMode: String = "emoji-movie") async throws -> [LeaderboardEntryR] {
        guard let url = URL(string: "\(baseURL)/scores/leaderboard?gameMode=\(gameMode)") else {
            throw NSError(domain: "Invalid URL", code: -1)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        
        if let token = AuthService.shared.getAccessToken() {
            request.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw NSError(domain: "Failed to fetch leaderboard", code: -1)
        }
        
        let decoder = JSONDecoder()
        return try decoder.decode([LeaderboardEntryR].self, from: data)
    }
    
    func getUserStats(userId: String) async throws -> GameUserStats? {
        guard let url = URL(string: "\(baseURL)/scores/stats/\(userId)") else {
            throw NSError(domain: "Invalid URL", code: -1)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        if let token = AuthService.shared.getAccessToken() {
            request.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            return nil
        }
        
        let decoder = JSONDecoder()
        return try decoder.decode(GameUserStats.self, from: data)
    }
    
    func getUserRank(userId: String, gameMode: String = "emoji-movie") async throws -> Int? {
        guard let url = URL(string: "\(baseURL)/scores/rank/\(userId)?gameMode=\(gameMode)") else {
            throw NSError(domain: "Invalid URL", code: -1)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        if let token = AuthService.shared.getAccessToken() {
            request.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            return nil
        }
        
        let decoder = JSONDecoder()
        let rankResponse = try decoder.decode(UserRankResponse.self, from: data)
        return rankResponse.rank
    }
}
