struct LoginResponse: Codable {
    // Tokens may be absent in some backend responses; keep them optional
    let accessToken: String?
    let refreshToken: String?
    let userId: String?
    let message: String?
    let email: String?
    let username: String?
    let hasCompletedSetup: Bool?
}
