import Foundation

struct ModerationRequest: Codable {
    let input: String
}

struct ModerationResponse: Codable {
    let result: String
}

class ModerationService {
    static let shared = ModerationService()
    
    private init() {}
    
    func checkContent(_ text: String) async throws -> Bool {
        let url = URL(string: "\(APIService.shared.baseURL)/moderation/check")!
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let requestBody = ModerationRequest(input: text)
        request.httpBody = try JSONEncoder().encode(requestBody)
        
        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            let response = try JSONDecoder().decode(ModerationResponse.self, from: data)
            return response.result == "safe"
        } catch {
            print("❌ Moderation check failed: \(error.localizedDescription)")
            // Default to safe if moderation service fails
            return true
        }
    }
}
