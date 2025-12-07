import Foundation

// MARK: - Request Models
struct WhatIfRequest: Codable {
    let showName: String
    let whatIfPrompt: String
}

struct WhatIfContinueRequest: Codable {
    let whatIfId: String
    let chosenId: String // "a", "b", or "c"
}

// MARK: - Response Models
struct WhatIfChoice: Codable, Identifiable {
    let id: String?
    let text: String?
    let previewLine: String?
    let consequence: String?
    
    // Computed safe ID for Identifiable
    var safeId: String { id ?? UUID().uuidString }
}

struct WhatIfChoicesAudio: Codable {
    let a: String
    let b: String
    let c: String
    
    func audioURL(for choiceId: String) -> String {
        switch choiceId {
        case "a": return a
        case "b": return b
        case "c": return c
        default: return ""
        }
    }
}

struct WhatIfAudio: Codable {
    let narration: String
    let choices: WhatIfChoicesAudio
}

struct WhatIfResponse: Codable, Identifiable {
    let whatIfId: String
    let title: String
    let scene: String
    let audio: WhatIfAudio
    let choices: [WhatIfChoice]?
    let isEnded: Bool?
    
    var id: String { whatIfId }
}

struct SavedScenario: Codable, Identifiable {
    let _id: String
    let whatIfId: String
    let showName: String
    let initialPrompt: String
    let title: String
    let isEnded: Bool? // Optional to be safe
    let updatedAt: String?
    let lastResponse: WhatIfResponse? // Optional in case of mismatch
    
    var id: String { _id }
}
