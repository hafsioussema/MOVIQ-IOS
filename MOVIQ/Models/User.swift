import Foundation

struct User: Codable {
    let email: String
    let password: String
}

// MARK: - User Profile Response from /user/me
struct UserProfile: Codable {
    var id: String
    var email: String?
    var username: String?
    var dateOfBirth: String?
    var gender: String?
    var bio: String?
    var avatar: String?
    var hasCompletedSetup: Bool?
    var country: String?
    var preferredLanguages: [String]?
    var favoriteGenres: [String]?
    var watchFrequency: String?
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case email
        case username
        case dateOfBirth
        case gender
        case bio
        case avatar
        case hasCompletedSetup
        case country
        case preferredLanguages
        case favoriteGenres
        case watchFrequency
    }
}

// MARK: - Update User Data Request
struct UpdateUserData: Codable {
    let dateOfBirth: String
    let gender: String
    let bio: String?
}
