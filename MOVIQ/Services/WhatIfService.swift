import Foundation

class WhatIfService {
    static let shared = WhatIfService()
    private init() {}
    
    // MARK: - Generate What-If Scenario
    func generate(showName: String, whatIfPrompt: String) async throws -> WhatIfResponse {
        let request = WhatIfRequest(showName: showName, whatIfPrompt: whatIfPrompt)
        let body = try JSONEncoder().encode(request)
        
        return try await APIService.shared.makeRequest(
            endpoint: "/whatif/generate",
            method: "POST",
            body: body
        )
    }
    
    // MARK: - Continue Story
    func continueStory(whatIfId: String, chosenId: String) async throws -> WhatIfResponse {
        let request = WhatIfContinueRequest(whatIfId: whatIfId, chosenId: chosenId)
        let body = try JSONEncoder().encode(request)
        
        return try await APIService.shared.makeRequest(
            endpoint: "/whatif/continue",
            method: "POST",
            body: body
        )
    }
    
    // MARK: - Fetch Saved Stories
    func fetchSavedStories() async throws -> [SavedScenario] {
        do {
            let stories: [SavedScenario] = try await APIService.shared.makeRequest(
                endpoint: "/whatif/stories",
                method: "GET"
            )
            print("✅ Fetched \(stories.count) saved stories")
            return stories
        } catch {
            print("❌ Error fetching saved stories: \(error)")
            // To debug decoding errors specifically, we might need a custom decoding attempt here if APIService hides it
            // checking decoding error details:
            if let decodingError = error as? DecodingError {
                switch decodingError {
                case .keyNotFound(let key, let context):
                    print("❌ Key not found: \(key) in \(context.codingPath)")
                case .typeMismatch(let type, let context):
                    print("❌ Type mismatch: \(type) in \(context.codingPath)")
                case .valueNotFound(let type, let context):
                    print("❌ Value not found: \(type) in \(context.codingPath)")
                case .dataCorrupted(let context):
                    print("❌ Data corrupted: \(context)")
                @unknown default:
                    print("❌ Unknown decoding error")
                }
            }
            throw error
        }
    }

    // MARK: - Fetch Text from URL (for TTS)
    func fetchNarrationText(from url: String) async throws -> String {
        // ... (existing implementation)
        guard let textUrl = URL(string: url) else {
            throw APIError.invalidURL
        }
        
        let (data, _) = try await URLSession.shared.data(from: textUrl)
        guard let text = String(data: data, encoding: .utf8) else {
            throw APIError.decodingError
        }
        
        return text
    }
}
