import Foundation
import Combine

@MainActor
class RegisterViewModel: ObservableObject {
    @Published var fullName = ""
    @Published var email = ""
    @Published var password = ""
    @Published var confirmPassword = ""
    
    @Published var fullNameError: String? = nil
    @Published var emailError: String? = nil
    @Published var passwordError: String? = nil
    @Published var confirmPasswordError: String? = nil
    
    @Published var isLoading = false
    @Published var errorMessage: String? = nil
    @Published var isRegistered = false
    @Published var isValid = false
    
    // ✅ Pour afficher l’alerte
    @Published var showAlert = false
    @Published var alertTitle = ""
    @Published var alertMessage = ""
    
    // Suivi des interactions
    @Published var hasEditedName = false
    @Published var hasEditedEmail = false
    @Published var hasEditedPassword = false
    @Published var hasEditedConfirm = false
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        Publishers.CombineLatest4($fullName, $email, $password, $confirmPassword)
            .sink { [weak self] name, email, pass, confirm in
                self?.validate(name: name, email: email, password: pass, confirmPassword: confirm)
            }
            .store(in: &cancellables)
    }
    
    private func validate(name: String, email: String, password: String, confirmPassword: String) {
        fullNameError = nil
        emailError = nil
        passwordError = nil
        confirmPasswordError = nil
        errorMessage = nil
        
        // ✅ Full Name
        if hasEditedName {
            if name.isEmpty {
                fullNameError = "Full name is required."
            } else if name.count < 3 {
                fullNameError = "Name too short."
            }
        }
        
        // ✅ Email
        if hasEditedEmail {
            if email.isEmpty {
                emailError = "Email is required."
            } else if !isValidEmail(email) {
                emailError = "Invalid email format."
            }
        }
        
        // ✅ Password
        if hasEditedPassword {
            if password.isEmpty {
                passwordError = "Password is required."
            } else if password.count < 6 {
                passwordError = "At least 6 characters."
            } else if !password.contains(where: { $0.isNumber }) {
                passwordError = "Must contain at least one number."
            }
        }
        
        // ✅ Confirm Password
        if hasEditedConfirm {
            if confirmPassword.isEmpty {
                confirmPasswordError = "Please confirm your password."
            } else if confirmPassword != password {
                confirmPasswordError = "Passwords do not match."
            }
        }
        
        // ✅ Tout est valide ?
        isValid = [
            fullNameError,
            emailError,
            passwordError,
            confirmPasswordError
        ].allSatisfy { $0 == nil } &&
        !name.isEmpty &&
        !email.isEmpty &&
        !password.isEmpty &&
        !confirmPassword.isEmpty
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
        return NSPredicate(format: "SELF MATCHES %@", emailRegex)
            .evaluate(with: email)
    }
    
    func register() {
        guard isValid else {
            errorMessage = "Please fix the highlighted errors."
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        let registerData = RegisterRequest(
            username: fullName.trimmingCharacters(in: .whitespacesAndNewlines),
            email: email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
            password: password
        )
        
        guard let jsonData = try? JSONEncoder().encode(registerData) else {
            self.errorMessage = "Error preparing request"
            self.isLoading = false
            return
        }
        
        Task {
            do {
                print("📤 Sending registration data:", String(data: jsonData, encoding: .utf8) ?? "")
                
                let signupResponse: SignupResponse = try await APIService.shared.makeRequest(
                    endpoint: "/auth/signup",
                    method: "POST",
                    body: jsonData
                )

                print("📥 Received signup response:", signupResponse)

                self.isLoading = false
                self.isRegistered = true
                self.alertTitle = "Success 🎉"
                self.alertMessage = "Your account has been created successfully."
                self.showAlert = true
                
            } catch let error as APIError {
                print("❌ API Error:", error)
                self.isLoading = false
                
                switch error {
                case .httpError(let code):
                    if code == 400 || code == 409 {
                        // ⚠️ Cas spécifique : email déjà utilisé
                        self.alertTitle = "Email Already Used"
                        self.alertMessage = "This email is already registered. Please log in instead."
                        self.showAlert = true
                    } else {
                        self.alertTitle = "Server Error"
                        self.alertMessage = "An unexpected error occurred (code \(code))."
                        self.showAlert = true
                    }
                case .networkError:
                    self.alertTitle = "Network Error"
                    self.alertMessage = "Unable to connect to the server. Check your connection."
                    self.showAlert = true
                case .decodingError:
                    self.alertTitle = "Decoding Error"
                    self.alertMessage = "Invalid response format from server."
                    self.showAlert = true
                default:
                    self.alertTitle = "Error"
                    self.alertMessage = "An unknown error occurred."
                    self.showAlert = true
                }
                
            } catch {
                self.isLoading = false
                self.alertTitle = "Error"
                self.alertMessage = "Unexpected error: \(error.localizedDescription)"
                self.showAlert = true
            }
        }
    }
}
