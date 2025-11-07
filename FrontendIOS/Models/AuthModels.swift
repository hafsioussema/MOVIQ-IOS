import Foundation

// Request models
struct RegisterRequest: Codable {
    let username: String
    let email: String
    let password: String
    
    enum CodingKeys: String, CodingKey {
        case username
        case email
        case password
    }
}

// Response models
struct AuthResponse: Codable {
    let message: String?
    let accessToken: String?
    let user: UserResponse?
}

struct UserResponse: Codable {
    // Mongoose returns `_id` field. Keep both to be safe.
    let _id: String?
    let id: String? // optional alias if backend provides `id`
    let username: String?
    let email: String?
    let role: String?
    let createdAt: String?
    let updatedAt: String?
}

// Response returned by signup (mongoose document)
struct SignupResponse: Codable {
    let _id: String?
    let username: String?
    let email: String?
    let role: String?
    let createdAt: String?
    let updatedAt: String?
}