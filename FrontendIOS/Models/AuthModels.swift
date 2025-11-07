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

// OTP Models
struct OtpSend: Codable {
    let contact: String
}

struct OtpVerify: Codable {
    let contact: String
    let otp: String
}

// Reset Password Models
struct ResetPasswordRequest: Codable {
    let resetToken: String
}

struct ResetPasswordData: Codable {
    let resetToken: String
    let newPassword: String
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

// OTP Response - Flexible to handle different backend formats
struct OtpResponse: Codable {
    let message: String?
    let resetToken: String?
    let token: String?  // Alternative field name
    let data: OtpResponseData?
    
    enum CodingKeys: String, CodingKey {
        case message
        case resetToken
        case token
        case data
    }
}

// Support for nested data object
struct OtpResponseData: Codable {
    let resetToken: String?
    let token: String?
    
    enum CodingKeys: String, CodingKey {
        case resetToken
        case token
    }
}

// Reset Password Response - Handle empty or minimal responses
struct ResetResponse: Codable {
    let message: String?
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        message = try container.decodeIfPresent(String.self, forKey: .message)
    }
    
    enum CodingKeys: String, CodingKey {
        case message
    }
}

// Empty Response for endpoints that return nothing
struct EmptyResponse: Codable {
    init(from decoder: Decoder) throws {
        // Accept any valid JSON or empty response
    }
}