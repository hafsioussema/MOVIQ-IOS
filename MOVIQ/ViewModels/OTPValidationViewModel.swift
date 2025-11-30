import Foundation
import Combine

@MainActor
class OTPValidationViewModel: ObservableObject {
    @Published var otpCode: String = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isSuccess = false
    @Published var resetToken: String = ""
    
    var contact: String = ""
    var method: String = ""
    
    var isValid: Bool {
        otpCode.count == 6
    }
    
    func verifyOTP() {
        guard isValid else {
            errorMessage = "Please enter the 6-digit code."
            return
        }
        
        guard !contact.isEmpty else {
            errorMessage = "Contact information is missing."
            return
        }
        
        print("🔐 Verifying OTP:")
        print("  - Contact: \(contact)")
        print("  - OTP Code: \(otpCode)")
        print("  - Method: \(method)")
        
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                print("📞 Calling AuthService.verifyOtp()...")
                let token = try await AuthService.shared.verifyOtp(
                    contact: contact,
                    otp: otpCode
                )
                print("✅ OTP verified! Reset token received: \(token.isEmpty ? "EMPTY" : token.prefix(20))...")
                self.resetToken = token
                self.isLoading = false
                self.isSuccess = true
            } catch let error as APIError {
                print("❌ OTP Verification failed: \(error)")
                self.isLoading = false
                switch error {
                case .httpError(let code):
                    if code == 400 || code == 401 {
                        self.errorMessage = "Invalid OTP code."
                    } else {
                        self.errorMessage = "Error: \(code)"
                    }
                case .networkError:
                    self.errorMessage = "Network error. Please try again."
                case .decodingError:
                    self.errorMessage = "Invalid response from server."
                default:
                    self.errorMessage = "Verification failed."
                }
            } catch {
                print("❌ Unexpected Error: \(error)")
                self.isLoading = false
                self.errorMessage = "Unexpected error: \(error.localizedDescription)"
            }
        }
    }
}
