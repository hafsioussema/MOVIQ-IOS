import Foundation
import Combine

class OTPValidationViewModel: ObservableObject {
    @Published var otpCode: String = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isSuccess = false
    
    private let validCode = "123456" // à remplacer par code réel (backend NestJS)
    
    var isValid: Bool {
        otpCode.count == 6
    }
    
    func verifyOTP() {
        guard isValid else {
            errorMessage = "Please enter the 6-digit code."
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.isLoading = false
            if self.otpCode == self.validCode {
                self.isSuccess = true
            } else {
                self.errorMessage = "Invalid code. Please try again."
            }
        }
    }
}
