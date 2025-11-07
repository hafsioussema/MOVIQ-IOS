import Foundation
import Combine

class ResetPasswordViewModel: ObservableObject {
    @Published var newPassword = ""
    @Published var confirmPassword = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isSuccess = false
    @Published var hasEdited = false
    
    var isValid: Bool {
        validatePassword(newPassword) && confirmPassword == newPassword
    }
    
    // MARK: - Validation
    private func validatePassword(_ password: String) -> Bool {
        return password.count >= 8
    }
    
    var fieldError: String? {
        guard hasEdited else { return nil }
        if newPassword.isEmpty || confirmPassword.isEmpty {
            return "Please fill all fields."
        }
        if !validatePassword(newPassword) {
            return "Password must be at least 8 characters."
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
        
        isLoading = true
        errorMessage = nil
        
        // Simule un appel backend NestJS
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.isLoading = false
            self.isSuccess = true
        }
    }
}
