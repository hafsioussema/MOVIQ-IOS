import Foundation
import Combine

enum ResetMethod {
    case email
    case sms
}

@MainActor
class ForgotPasswordViewModel: ObservableObject {
    @Published var method: ResetMethod = .email
    @Published var email = ""
    @Published var phone = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isSuccess = false
    @Published var hasEdited = false
    
    var isValid: Bool {
        switch method {
        case .email:
            return validateEmail(email)
        case .sms:
            return validatePhone(phone)
        }
    }
    
    // MARK: - Validation
    
    private func validateEmail(_ email: String) -> Bool {
        let regex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
        return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: email)
    }
    
    private func validatePhone(_ phone: String) -> Bool {
        let regex = "^[0-9]{8,15}$"
        return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: phone)
    }
    
    var fieldError: String? {
        guard hasEdited else { return nil }
        switch method {
        case .email:
            if email.isEmpty { return "Please enter your email." }
            if !validateEmail(email) { return "Invalid email format." }
        case .sms:
            if phone.isEmpty { return "Please enter your phone number." }
            if !validatePhone(phone) { return "Invalid phone number." }
        }
        return nil
    }
    
    // MARK: - Action
    
    func sendReset() {
        guard isValid else {
            errorMessage = "Please enter valid information."
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        let contact = method == .email ? email : phone
        
        Task {
            do {
                try await AuthService.shared.sendOtp(contact: contact)
                self.isLoading = false
                self.isSuccess = true
            } catch let error as APIError {
                self.isLoading = false
                switch error {
                case .httpError(let code):
                    if code == 404 {
                        self.errorMessage = "Email or phone not found."
                    } else {
                        self.errorMessage = "Error: \(code)"
                    }
                case .networkError:
                    self.errorMessage = "Network error. Please try again."
                case .decodingError:
                    self.errorMessage = "Invalid response from server."
                default:
                    self.errorMessage = "An error occurred."
                }
            } catch {
                self.isLoading = false
                self.errorMessage = "Unexpected error: \(error.localizedDescription)"
            }
        }
    }
}
