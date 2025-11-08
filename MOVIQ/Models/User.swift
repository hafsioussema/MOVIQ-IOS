import Foundation

struct User: Codable {
    let email: String
    let password: String
}

// MARK: - User Profile Response from /user/me
struct UserProfile: Codable {
    let id: String
    let email: String
    let username: String
    let dateOfBirth: String?
    let gender: String?
    let bio: String?
    let avatar: String?
    let hasCompletedSetup: Bool
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case email
        case username
        case dateOfBirth
        case gender
        case bio
        case avatar
        case hasCompletedSetup
    }
}

// MARK: - Update User Data Request
struct UpdateUserData: Codable {
    let dateOfBirth: String
    let gender: String
    let bio: String?
}
