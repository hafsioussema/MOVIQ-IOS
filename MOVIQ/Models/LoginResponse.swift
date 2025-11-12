struct LoginResponse: Codable {
    let accessToken: String
    let refreshToken: String
    let userId: String?
    let message: String?
    let email: String?
    let username: String?
    let hasCompletedSetup: Bool?
}