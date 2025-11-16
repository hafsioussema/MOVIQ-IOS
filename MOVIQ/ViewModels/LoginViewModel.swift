import Foundation
import Combine

@MainActor
class LoginViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var isLoading = false
    @Published var errorMessage: String? = nil
    @Published var username: String = ""
    @Published var userProfile: UserProfile? = nil
    
    var onLoginSuccess: ((UserProfile) -> Void)?
    
    @Published var isGoogleAuthenticating = false

    
    func login(rememberMe: Bool = false) async {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedEmail.isEmpty, !trimmedPassword.isEmpty else {
            errorMessage = "Please enter your email and password."
            return
        }

        isLoading = true
        errorMessage = nil
        
        do {
            let body = ["email": trimmedEmail, "password": trimmedPassword]
            let jsonData = try JSONSerialization.data(withJSONObject: body)
            
            // Use LoginResponse to capture refreshToken when backend returns it
            let response: LoginResponse = try await APIService.shared.makeRequest(
                endpoint: "/auth/login",
                method: "POST",
                body: jsonData
            )
            
            if let token = response.accessToken {
                print("✅ Auth success: \(token)")

                // Update tokens for current session and optionally persist for Remember Me
                AuthService.shared.updateTokens(
                    accessToken: token,
                    refreshToken: response.refreshToken,
                    rememberUser: rememberMe
                )
                if rememberMe {
                    print("✅ Token saved (remember me)")
                } else {
                    print("ℹ️ Remember me not enabled — tokens kept for session only")
                }

                // ✅ Check user profile to determine navigation
                await checkUserSetupStatus()

            } else {
                errorMessage = response.message ?? "Unexpected response from server."
            }
            
        } catch APIError.httpError(let code) {
            if code == 400 || code == 401 {
                errorMessage = "Invalid email or password."
            } else {
                errorMessage = "Server error (\(code))."
            }
        } catch {
            errorMessage = "Network error. Please check your connection."
        }
        
        isLoading = false
    }
    
    /// Initiate Google OAuth sign-in flow
    func signInWithGoogle(rememberMe: Bool = false) async {
        isGoogleAuthenticating = true
        errorMessage = nil
        
        do {
            print("🔐 Starting Google sign-in...")
            
            // Step 1: Initiate OAuth and get authorization code
            let authCode = try await GoogleAuthService.shared.initiateGoogleLogin()
            print("✅ Received authorization code: \(authCode.prefix(20))...")
            
            // Step 2: Exchange code for tokens
            let response = try await GoogleAuthService.shared.exchangeCodeForTokens(code: authCode)
            print("✅ Tokens received from backend")
            
            // Step 3: Update tokens for session and persist based on Remember Me
            if let accessToken = response.accessToken {
                AuthService.shared.updateTokens(
                    accessToken: accessToken,
                    refreshToken: response.refreshToken,
                    rememberUser: rememberMe
                )
                if rememberMe {
                    print("✅ Token saved (remember me)")
                } else {
                    print("ℹ️ Remember me not enabled — tokens kept for session only")
                }
            } else {
                print("❌ Google authentication succeeded but no access token was returned.")
                errorMessage = "Google sign-in failed. Please try again."
                isGoogleAuthenticating = false
                return
            }
            
            // Step 4: Fetch user profile
            let profile = try await AuthService.shared.getUserProfile()
            UserDefaults.standard.set(profile.id, forKey: "userId")
            print("✅ Saved userId:", profile.id)

            userProfile = profile
            username = profile.username ?? ""
            
            // Save userId for later use
            AuthService.shared.saveUserId(profile.id)
            print("✅ UserId saved: \(profile.id)")
            
            // Step 5: Notify parent (AppViewModel) via callback
            onLoginSuccess?(profile)
            
        } catch GoogleAuthError.cancelled {
            print("⚠️ User cancelled Google sign-in")
            errorMessage = nil // Don't show error for user cancellation
        } catch {
            print("❌ Google sign-in failed: \(error)")
            errorMessage = "Google sign-in failed. Please try again."
        }
        
        isGoogleAuthenticating = false
    }
    
    /// Check if user has completed setup and notify parent
    private func checkUserSetupStatus() async {
        do {
            let profile = try await AuthService.shared.getUserProfile()
            userProfile = profile
            username = profile.username ?? ""
            
            // Save userId for later use
            AuthService.shared.saveUserId(profile.id)
            print("✅ UserId saved: \(profile.id)")
            
            
            
            // Notify parent (AppViewModel) via callback
            onLoginSuccess?(profile)
            
        } catch {
            print("❌ Error fetching user profile: \(error)")
            errorMessage = "Unable to fetch user profile. Please try again."
            isLoading = false
        }
    }
}
