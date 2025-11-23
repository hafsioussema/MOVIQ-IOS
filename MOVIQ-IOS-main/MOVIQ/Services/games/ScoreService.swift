import Foundation

class ScoreService {

    static let shared = ScoreService()
    private init() {}

    func saveScore(
        userId: String,
        score: Int,
        difficulty: String,
        completion: @escaping (Bool) -> Void
    ) {

        let urlString = "http://localhost:3000/scores"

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
}
