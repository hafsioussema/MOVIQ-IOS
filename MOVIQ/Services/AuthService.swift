import Foundation

class AuthService {
    static let shared = AuthService()
    private init() {}
    
    // Key names stored in Keychain
    private let accessKey = "moviq_access_token"
    private let refreshKey = "moviq_refresh_token"
    private let userIdKey = "moviq_user_id"
    
    // Volatile (in-memory) session tokens — cleared when app terminates
    private var volatileAccessToken: String?
    private var volatileRefreshToken: String?
    private var volatileUserId: String?

    // Backward-compatible single-token save (keeps API used elsewhere)
    func saveToken(_ token: String, refreshToken: String? = nil) {
        updateTokens(accessToken: token, refreshToken: refreshToken, rememberUser: true)
    }

    // Save both tokens explicitly
    func saveTokens(accessToken: String, refreshToken: String?) {
        updateTokens(accessToken: accessToken, refreshToken: refreshToken, rememberUser: true)
    }
    
    /// Update session tokens and optionally persist them depending on Remember Me
    func updateTokens(accessToken: String, refreshToken: String?, rememberUser: Bool) {
        // Always keep tokens in-memory for the current session
        volatileAccessToken = accessToken
        volatileRefreshToken = refreshToken
        
        if rememberUser {
            persistTokens(accessToken: accessToken, refreshToken: refreshToken)
        } else {
            clearPersistentTokens()
        }
    }
    
    private func persistTokens(accessToken: String, refreshToken: String?) {
        let _ = KeychainManager.save(key: accessKey, value: accessToken)
        if let refresh = refreshToken {
            let _ = KeychainManager.save(key: refreshKey, value: refresh)
        }
    }
    
    private func clearPersistentTokens() {
        let _ = KeychainManager.delete(key: accessKey)
        let _ = KeychainManager.delete(key: refreshKey)
    }
    
    private func clearSessionTokens() {
        volatileAccessToken = nil
        volatileRefreshToken = nil
        volatileUserId = nil
    }

    // Return access token (keeps same name used in other files)
    func getToken() -> String? {
        return volatileAccessToken ?? KeychainManager.read(key: accessKey)
    }

    func getAccessToken() -> String? { return getToken() }
    func getRefreshToken() -> String? { return volatileRefreshToken ?? KeychainManager.read(key: refreshKey) }
    
    func saveUserId(_ userId: String) {
        volatileUserId = userId
        let _ = KeychainManager.save(key: userIdKey, value: userId)
    }
    
    func getUserId() -> String? {
        return volatileUserId ?? KeychainManager.read(key: userIdKey)
    }

    func isLoggedIn() -> Bool {
        return getAccessToken() != nil
    }
    
    func logout() async throws {
        guard let token = getToken() else {
            print("⚠️ No token found, clearing local data")
            clearLocalData()
            return
        }
        
        print("📤 Logging out user...")
        
        do {
            // Call backend logout endpoint
            struct LogoutResponse: Codable {
                let message: String?
            }
            
            let _: LogoutResponse = try await APIService.shared.makeRequest(
                endpoint: "/auth/logout",
                method: "POST",
                headers: ["Authorization": "Bearer \(token)"]
            )
            
            print("✅ Logout successful on backend")
            
        } catch {
            print("⚠️ Backend logout failed: \(error), clearing local data anyway")
            // Continue to clear local data even if backend call fails
        }
        
        clearLocalData()
    }
    
    private func clearLocalData() {
        clearSessionTokens()
        clearPersistentTokens()
        print("👋 User logged out - local data cleared (Keychain)")
    }
    
    // MARK: - User Profile Operations
    
    /// Get current user profile
    func getUserProfile() async throws -> UserProfile {
        guard let token = getToken() else {
            throw APIError.noData
        }
        
        print("📤 Fetching user profile...")
        
        let profile: UserProfile = try await APIService.shared.makeRequest(
            endpoint: "/user/me",
            method: "GET",
            headers: ["Authorization": "Bearer \(token)"]
        )
        
        print("✅ User profile fetched successfully")
        print("   Has completed setup: \(profile.hasCompletedSetup)")
        
        // ⭐⭐⭐ FIX: Save userId globally so score system works ⭐⭐⭐
           UserDefaults.standard.set(profile.id, forKey: "userId")
           print("💾 Saved userId for scoring:", profile.id)
        
        return profile
    }
    
    /// Update user profile data
    func updateUserProfile(dateOfBirth: String, gender: String, bio: String?) async throws {
        guard let token = getToken() else {
            throw APIError.noData
        }
        
        let updateData = UpdateUserData(
            dateOfBirth: dateOfBirth,
            gender: gender,
            bio: bio
        )
        
        guard let jsonData = try? JSONEncoder().encode(updateData) else {
            throw APIError.noData
        }
        
        print("📤 Updating user profile...")
        if let jsonString = String(data: jsonData, encoding: .utf8) {
            print("   Request body: \(jsonString)")
        }
        
        let _: UserProfile = try await APIService.shared.makeRequest(
            endpoint: "/user/me",
            method: "PATCH",
            body: jsonData,
            headers: ["Authorization": "Bearer \(token)"]
        )
        
        print("✅ User profile updated successfully")
    }
    
    /// Update complete user profile with all onboarding data
    func updateCompleteUserProfile(_ profile: CompleteUserProfile) async throws {
        guard let token = getToken() else {
            throw APIError.noData
        }
        
        guard let jsonData = try? JSONEncoder().encode(profile) else {
            throw APIError.noData
        }
        
        print("📤 Updating complete user profile with all data...")
        if let jsonString = String(data: jsonData, encoding: .utf8) {
            print("   Request body: \(jsonString)")
        }
        
        let _: UserProfile = try await APIService.shared.makeRequest(
            endpoint: "/user/me",
            method: "PATCH",
            body: jsonData,
            headers: ["Authorization": "Bearer \(token)"]
        )
        
        print("✅ Complete profile updated successfully")
        print("   - Country, Languages, Genres, Watch Frequency saved!")
    }
    
    /// Upload user avatar
    func uploadAvatar(imageData: Data) async throws -> String {
        guard let token = getToken() else {
            throw APIError.noData
        }
        
        guard let url = URL(string: APIService.shared.baseURL + "/user/avatar") else {
            throw APIError.invalidURL
        }
        
        print("📤 Uploading avatar...")
        
        let boundary = UUID().uuidString
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        var body = Data()
        
        // Add image data
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"avatar.jpg\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n".data(using: .utf8)!)
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.networkError(NSError(domain: "", code: -1))
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.httpError(httpResponse.statusCode)
        }
        
        struct AvatarResponse: Codable {
            let message: String?
            let avatar: String?
        }
        
        let decoder = JSONDecoder()
        let avatarResponse = try decoder.decode(AvatarResponse.self, from: data)
        
        print("✅ Avatar uploaded successfully")
        return avatarResponse.avatar ?? ""
    }
    
    /// Complete user setup
    func completeSetup() async throws {
        guard let token = getToken() else {
            throw APIError.noData
        }
        
        print("📤 Completing user setup...")
        
        struct CompleteSetupResponse: Codable {
            let hasCompletedSetup: Bool
        }
        
        let _: CompleteSetupResponse = try await APIService.shared.makeRequest(
            endpoint: "/auth/complete-setup",
            method: "POST",
            headers: ["Authorization": "Bearer \(token)"]
        )
        
        print("✅ User setup completed successfully")
    }
    
    // MARK: - OTP Operations
    
    /// Send OTP to email or phone
    func sendOtp(contact: String) async throws {
        let otpSend = OtpSend(contact: contact)
        
        guard let jsonData = try? JSONEncoder().encode(otpSend) else {
            throw APIError.noData
        }
        
        let _: OtpResponse = try await APIService.shared.makeRequest(
            endpoint: "/auth/send-otp",
            method: "POST",
            body: jsonData
        )
    }
    
    /// Verify OTP and get reset token
    func verifyOtp(contact: String, otp: String) async throws -> String {
        let otpVerify = OtpVerify(contact: contact, otp: otp)
        
        guard let jsonData = try? JSONEncoder().encode(otpVerify) else {
            throw APIError.noData
        }
        
        print("📤 Verifying OTP for contact: \(contact)")
        
        do {
            let response: OtpResponse = try await APIService.shared.makeRequest(
                endpoint: "/auth/verify-otp",
                method: "POST",
                body: jsonData
            )
            
            print("📥 OTP Response received")
            
            // Try to get the token from multiple possible locations
            if let resetToken = response.resetToken, !resetToken.isEmpty {
                print("✅ Reset token found in resetToken field: \(resetToken.prefix(20))...")
                return resetToken
            }
            
            if let token = response.token, !token.isEmpty {
                print("✅ Reset token found in token field: \(token.prefix(20))...")
                return token
            }
            
            if let data = response.data {
                if let resetToken = data.resetToken, !resetToken.isEmpty {
                    print("✅ Reset token found in data.resetToken: \(resetToken.prefix(20))...")
                    return resetToken
                }
                if let token = data.token, !token.isEmpty {
                    print("✅ Reset token found in data.token: \(token.prefix(20))...")
                    return token
                }
            }
            
            // If we get here, no token was found
            print("❌ No reset token found in any response field")
            print("   Response message: \(response.message ?? "nil")")
            throw APIError.decodingError
            
        } catch let error as APIError {
            print("❌ Error verifying OTP: \(error)")
            throw error
        }
    }
    
    /// Reset password with reset token and new password
    func resetPassword(resetToken: String, newPassword: String) async throws {
        let resetData = ResetPasswordData(
            resetToken: resetToken,
            newPassword: newPassword
        )
        
        guard let jsonData = try? JSONEncoder().encode(resetData) else {
            throw APIError.noData
        }
        
        print("🔐 Reset Password Request:")
        if let jsonString = String(data: jsonData, encoding: .utf8) {
            print("   Request body: \(jsonString)")
        }
        print("   Endpoint: PUT /auth/reset-password")
        
        do {
            let _: ResetResponse = try await APIService.shared.makeRequest(
                endpoint: "/auth/reset-password",
                method: "PUT",
                body: jsonData
            )
            print("✅ Password reset successful!")
        } catch let error {
            print("❌ Password reset failed: \(error)")
            throw error
        }
    }
}
