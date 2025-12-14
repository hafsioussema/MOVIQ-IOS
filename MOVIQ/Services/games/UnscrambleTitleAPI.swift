import Foundation

// MARK: - Models
struct UnscrambleQuestion: Codable {
    let scrambledTitle: String
    let availableLetters: [String] // Array of letters for tiles
    let correctTitle: String
    let hint: String
    let year: Int
}

struct UnscrambleValidateResponse: Codable {
    let correct: Bool
    let correctAnswer: String
}

// MARK: - API Service
class UnscrambleTitleAPI {
    static let shared = UnscrambleTitleAPI()
    private let baseURL = AppConfig.baseURL // Adjust if needed
    
    private init() {}
    
    func generateQuestions(rounds: Int = 5, difficulty: String = "medium", category: String = "general") async throws -> [UnscrambleQuestion] {
        guard let url = URL(string: "\(baseURL)/games/unscramble-title/generate") else {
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
        
        return try JSONDecoder().decode([UnscrambleQuestion].self, from: data)
    }
    
    func validateAnswer(userAnswer: String, correctAnswer: String) async throws -> UnscrambleValidateResponse {
        guard let url = URL(string: "\(baseURL)/games/unscramble-title/validate") else {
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
        
        return try JSONDecoder().decode(UnscrambleValidateResponse.self, from: data)
    }
}
