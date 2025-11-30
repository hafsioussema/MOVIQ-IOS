import Foundation
import Combine

@MainActor
class ResetPasswordViewModel: ObservableObject {
    @Published var newPassword = ""
    @Published var confirmPassword = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isSuccess = false
    @Published var hasEdited = false
    
    var resetToken: String = ""
    
    var isValid: Bool {
        validatePassword(newPassword) && confirmPassword == newPassword
    }
    
    // MARK: - Validation
    private func validatePassword(_ password: String) -> Bool {
        return password.count >= 6 && password.contains(where: { $0.isNumber })
    }
    
    var fieldError: String? {
        guard hasEdited else { return nil }
        if newPassword.isEmpty || confirmPassword.isEmpty {
            return "Please fill all fields."
        }
        if newPassword.count < 6 {
            return "Password must be at least 6 characters."
        }
        if !newPassword.contains(where: { $0.isNumber }) {
            return "Must contain at least one number."
        }
        if confirmPassword != newPassword {
            return "Passwords do not match."
        }
        return nil
    }
    
    // MARK: - Action
    func resetPassword() {
        guard isValid else {
            errorMessage = "Please enter valid information."
            return
        }
        
        // Debug: Show if token is empty
        if resetToken.isEmpty {
            print("⚠️ WARNING: Reset token is empty! This may cause the reset to fail.")
        }
        
        isLoading = true
        errorMessage = nil
        
        print("🔄 Starting password reset...")
        print("📝 Reset Token: \(resetToken.isEmpty ? "EMPTY" : resetToken.prefix(20))...")
        print("🔐 New Password Length: \(newPassword.count)")
        
        Task {
            do {
                print("📤 Sending reset password request to /auth/reset-password...")
                try await AuthService.shared.resetPassword(
                    resetToken: resetToken,
                    newPassword: newPassword
                )
                print("✅ Password reset successful!")
                self.isLoading = false
                self.isSuccess = true
            } catch let error as APIError {
                print("❌ API Error: \(error)")
                self.isLoading = false
                switch error {
                case .httpError(let code):
                    if code == 400 {
                        self.errorMessage = "Invalid reset token or password."
                    } else if code == 401 {
                        self.errorMessage = "Reset token expired."
                    } else {
                        self.errorMessage = "Error: \(code)"
                    }
                case .networkError:
                    self.errorMessage = "Network error. Please try again."
                case .decodingError:
                    self.errorMessage = "Invalid response from server."
                default:
                    self.errorMessage = "Failed to reset password."
                }
            } catch {
                print("❌ Unexpected Error: \(error)")
                self.isLoading = false
                self.errorMessage = "Unexpected error: \(error.localizedDescription)"
            }
        }
    }
}
