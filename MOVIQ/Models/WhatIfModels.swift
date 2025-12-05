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
    let id: String
    let text: String
    let previewLine: String
    let consequence: String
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
    let choices: [WhatIfChoice]
    
    var id: String { whatIfId }
}
