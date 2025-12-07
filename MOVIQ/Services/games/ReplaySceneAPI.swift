import Foundation

// MARK: - Models
struct ReplaySceneQuestion: Codable {
    let description: String
    let correctAnswer: String
    let options: [String]
    let year: Int
    let genre: String?
}

struct ReplaySceneValidateResponse: Codable {
    let correct: Bool
    let similarity: Double
}

// MARK: - API Service
class ReplaySceneAPI {
    static let shared = ReplaySceneAPI()
    private let baseURL = "http://localhost:3000" // Adjust if needed
    
    private init() {}
    
    func generateQuestions(rounds: Int = 5, difficulty: String = "medium", category: String = "general") async throws -> [ReplaySceneQuestion] {
        guard let url = URL(string: "\(baseURL)/games/movie-scene/generate") else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "rounds": rounds,
            "difficulty": difficulty,
            "category": category
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }
        
        return try JSONDecoder().decode([ReplaySceneQuestion].self, from: data)
    }
    
    func validateAnswer(userAnswer: String, correctAnswer: String) async throws -> ReplaySceneValidateResponse {
        guard let url = URL(string: "\(baseURL)/games/movie-scene/validate") else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "userAnswer": userAnswer,
            "correctAnswer": correctAnswer
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }
        
        return try JSONDecoder().decode(ReplaySceneValidateResponse.self, from: data)
    }
}
