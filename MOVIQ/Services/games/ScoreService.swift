import Foundation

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

    func saveScore(
        userId: String,
        score: Int,
        difficulty: String,
        completion: @escaping (Bool) -> Void
    ) {

        let urlString = "\(baseURL)/scores"

        guard let url = URL(string: urlString) else {
            print("❌ Invalid score URL:", urlString)
            completion(false)
            return
        }

        guard let token = AuthService.shared.getAccessToken() else {
            print("❌ No access token — cannot save score")
            completion(false)
            return
        }

        let payload: [String: Any] = [
            "userId": userId,
            "score": score,
            "difficulty": difficulty
        ]

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.httpBody = try? JSONSerialization.data(withJSONObject: payload)

        URLSession.shared.dataTask(with: request) { _, response, error in
            
            if let error = error {
                print("❌ Score POST failed:", error)
                completion(false)
                return
            }

            if let http = response as? HTTPURLResponse {
                print("📡 Score POST status code:", http.statusCode)
                completion(http.statusCode == 201)
            } else {
                completion(false)
            }

        }.resume()
    }
    
    // MARK: - Leaderboard
    func getLeaderboard(gameMode: String = "emoji-movie") async throws -> [LeaderboardEntryR] {
        guard let url = URL(string: "\(baseURL)/scores/leaderboard?gameMode=\(gameMode)") else {
            throw NSError(domain: "Invalid URL", code: -1)
        }
        
        guard let token = AuthService.shared.getAccessToken() else {
            throw NSError(domain: "No access token", code: -1)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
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
        
        guard let token = AuthService.shared.getAccessToken() else {
            throw NSError(domain: "No access token", code: -1)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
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
        
        guard let token = AuthService.shared.getAccessToken() else {
            throw NSError(domain: "No access token", code: -1)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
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
