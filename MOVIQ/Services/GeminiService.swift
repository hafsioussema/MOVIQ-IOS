import Foundation
import UIKit


// MARK: - Models for Gemini Film Detection

struct FilmSubject: Codable {
    let label: String
    let type: String  // "actor", "poster", "character", "other"
    let confidence: Double
    let bounding_box: [Double]?  // Array of coordinates [x1, y1, x2, y2] or null
    let metadata: [String: AnyCodable]?

    enum CodingKeys: String, CodingKey {
        case label, type, confidence, bounding_box, metadata
    }
}

struct GeminiFilmDetectionResult: Codable {
    let decision: String  // "film" or "not_film"
    let subjects: [FilmSubject]
    let confidence: Double?
    let timestamp: String?  // Keep as String to avoid date parsing issues

    enum CodingKeys: String, CodingKey {
        case decision, subjects, confidence, timestamp
    }
}

struct FilmAnalysisResponse: Codable {
    let detected: Bool
    let type: String
    let confidence: Double
    let subjects: [FilmSubject]
    let description: String?
}

// MARK: - Generic Codable for Mixed Types

enum AnyCodable: Codable {
    case null
    case bool(Bool)
    case int(Int)
    case double(Double)
    case string(String)
    case array([AnyCodable])
    case object([String: AnyCodable])

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()

        if container.decodeNil() {
            self = .null
        } else if let bool = try? container.decode(Bool.self) {
            self = .bool(bool)
        } else if let int = try? container.decode(Int.self) {
            self = .int(int)
        } else if let double = try? container.decode(Double.self) {
            self = .double(double)
        } else if let string = try? container.decode(String.self) {
            self = .string(string)
        } else if let array = try? container.decode([AnyCodable].self) {
            self = .array(array)
        } else if let object = try? container.decode([String: AnyCodable].self) {
            self = .object(object)
        } else {
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Cannot decode AnyCodable"
            )
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()

        switch self {
        case .null:
            try container.encodeNil()
        case .bool(let bool):
            try container.encode(bool)
        case .int(let int):
            try container.encode(int)
        case .double(let double):
            try container.encode(double)
        case .string(let string):
            try container.encode(string)
        case .array(let array):
            try container.encode(array)
        case .object(let object):
            try container.encode(object)
        }
    }
}

// MARK: - Gemini Service

class GeminiService {
    static let shared = GeminiService()

    private let apiService = APIService.shared

    private init() {}

    /// Detect film subjects in an image
    /// - Parameters:
    ///   - imageData: UIImage to analyze
    ///   - mimeType: MIME type of image (default: image/jpeg)
    /// - Returns: GeminiFilmDetectionResult with detected subjects
    func detectFilmSubjects(
        imageData: UIImage,
        mimeType: String = "image/jpeg"
    ) async throws -> GeminiFilmDetectionResult {
        // Convert UIImage to base64
        let imageBase64 = imageToBase64(imageData, mimeType: mimeType)

        let requestBody: [String: Any] = [
            "imageData": imageBase64,
            "mimeType": mimeType,
        ]

        let requestData = try JSONSerialization.data(withJSONObject: requestBody)

        let result: GeminiFilmDetectionResult = try await apiService.makeRequest(
            endpoint: AppConfig.Gemini.detectFilmSubjectsEndpoint,
            method: "POST",
            body: requestData
        )

        return result
    }

    /// Analyze film image with detailed information
    func analyzeFilmImage(
        imageData: UIImage,
        mimeType: String = "image/jpeg"
    ) async throws -> FilmAnalysisResponse {
        let imageBase64 = imageToBase64(imageData, mimeType: mimeType)

        let requestBody: [String: Any] = [
            "imageData": imageBase64,
            "mimeType": mimeType,
        ]

        let requestData = try JSONSerialization.data(withJSONObject: requestBody)

        let result: FilmAnalysisResponse = try await apiService.makeRequest(
            endpoint: AppConfig.Gemini.analyzeFilmImageEndpoint,
            method: "POST",
            body: requestData
        )

        return result
    }

    /// Batch detect film subjects in multiple images
    func batchDetectFilmSubjects(
        images: [UIImage],
        mimeType: String = "image/jpeg"
    ) async throws -> [GeminiFilmDetectionResult] {
        let base64Images = images.map { imageToBase64($0, mimeType: mimeType) }

        let requestBody: [String: Any] = [
            "images": base64Images,
            "mimeType": mimeType,
        ]

        let requestData = try JSONSerialization.data(withJSONObject: requestBody)

        let results: [GeminiFilmDetectionResult] = try await apiService.makeRequest(
            endpoint: AppConfig.Gemini.batchDetectEndpoint,
            method: "POST",
            body: requestData
        )

        return results
    }

    // MARK: - Private Helpers

    private func imageToBase64(_ image: UIImage, mimeType: String) -> String {
        let imageData: Data

        // Compress image to reduce size
        if mimeType == "image/jpeg" {
            // Compress JPEG with quality from config
            imageData = image.jpegData(compressionQuality: AppConfig.ImageProcessing.jpegCompressionQuality) ?? Data()
        } else if mimeType == "image/png" {
            imageData = image.pngData() ?? Data()
        } else {
            imageData = image.jpegData(compressionQuality: AppConfig.ImageProcessing.jpegCompressionQuality) ?? Data()
        }

        return imageData.base64EncodedString()
    }
}
