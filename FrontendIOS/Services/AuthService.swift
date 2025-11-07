import Foundation

class AuthService {
    static let shared = AuthService()
    private init() {}
    
    private let tokenKey = "accessToken"
    
    func saveToken(_ token: String) {
        UserDefaults.standard.set(token, forKey: tokenKey)
    }
    
    func getToken() -> String? {
        return UserDefaults.standard.string(forKey: tokenKey)
    }
    
    func logout() {
        UserDefaults.standard.removeObject(forKey: tokenKey)
        print("👋 User logged out")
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
