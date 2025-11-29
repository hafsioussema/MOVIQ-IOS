import Foundation

struct AudioAnalysisResult: Codable {
    let success: Bool
    let confidence: Double
    let type: String // "movie", "series", "trailer", "unknown"
    let title: String?
    let year: Int?
    let sceneType: String
    let actorsDetected: [String]
    let audioSignature: AudioSignature
    let psychologicalImpact: String
    let recommendations: Recommendations
    let blindModeQuestion: String?
    let socialMessage: String
    let transcription: String?
    
    enum CodingKeys: String, CodingKey {
        case success, confidence, type, title, year
        case sceneType = "scene_type"
        case actorsDetected = "actors_detected"
        case audioSignature = "audio_signature"
        case psychologicalImpact = "psychological_impact"
        case recommendations
        case blindModeQuestion = "blind_mode_question"
        case socialMessage = "social_message"
        case transcription
    }
}

struct AudioSignature: Codable {
    let musicStyle: String
    let dominantEmotion: String
    let environment: String
    
    enum CodingKeys: String, CodingKey {
        case musicStyle = "music_style"
        case dominantEmotion = "dominant_emotion"
        case environment
    }
}

struct Recommendations: Codable {
    let similar: [String]
    let opposite: [String]
    let hiddenGem: String
    
    enum CodingKeys: String, CodingKey {
        case similar, opposite
        case hiddenGem = "hidden_gem"
    }
}
