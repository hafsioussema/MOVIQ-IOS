import Foundation

// MARK: - Data Models

struct NineGuessQuestion: Codable {
    let question: String
    let category: String
    let correctAnswers: [String]
    let bombAnswers: [String]
    let allAnswers: [String]
}

// MARK: - API Service

class NineGuessAPI {
    static let shared = NineGuessAPI()
    private let baseURL = "http://localhost:3000"
    
    func generateQuestions(rounds: Int, difficulty: String, category: String) async throws -> [NineGuessQuestion] {
        let url = URL(string: "\(baseURL)/games/nine-guess/generate")!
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
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 201 else {
            throw URLError(.badServerResponse)
        }
        
        let questions = try JSONDecoder().decode([NineGuessQuestion].self, from: data)
        return questions
    }
}
