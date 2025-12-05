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
    
    // MARK: - Fetch Text from URL (for TTS)
    func fetchNarrationText(from url: String) async throws -> String {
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
