import SwiftUI

@MainActor
class AppViewModel: ObservableObject {
    @Published var isCheckingAuth = true
    @Published var isAuthenticated = false
    @Published var shouldShowOnboarding = false
    @Published var userProfile: UserProfile?
    @Published var hasServerError = false
    @Published var errorMessage: String? // For transient errors
    
    func showToast(message: String) {
        withAnimation {
            errorMessage = message
        }
    }
    
    init() {
        checkAuthentication()
    }
    
    /// Check if user is already logged in and fetch their profile
    func checkAuthentication() {
        isCheckingAuth = true
        
        // Check if token exists
        guard AuthService.shared.isLoggedIn() else {
            print("⚠️ No token found - user needs to login")
            isCheckingAuth = false
            isAuthenticated = false
            return
        }
        
        print("✅ Token found - validating with backend...")
        
        // Validate token and fetch user profile
        Task {
            do {
                let profile = try await AuthService.shared.getUserProfile()
                userProfile = profile
                
                // Save userId for later use
                AuthService.shared.saveUserId(profile.id)
                print("✅ UserId saved: \(profile.id)")
                
                if profile.hasCompletedSetup ?? false {
                    print("✅ User authenticated and setup complete - navigating to Home")
                    isAuthenticated = true
                    shouldShowOnboarding = false
                } else {
                    print("⚠️ User authenticated but setup incomplete - navigating to Onboarding")
                    isAuthenticated = true
                    shouldShowOnboarding = true
                }
                
                
            } catch APIError.httpError(401) {
                print("❌ Token is invalid or expired - user needs to login")
                // Clear invalid token
                try? await AuthService.shared.logout()
                isAuthenticated = false
                shouldShowOnboarding = false
                showToast(message: "Session expired. Please login again.")
            } catch APIError.httpError(500...599), APIError.networkError {
                // Server or Network Error
                print("❌ Server/Network Error - Cannot connect to server")
                hasServerError = true
                isAuthenticated = true // Keep local session if possible
                
            } catch {
                print("❌ Error checking authentication: \(error)")
                // On network error, let user stay logged in locally
                // They might be offline
                isAuthenticated = false
                shouldShowOnboarding = false
                showToast(message: "Error: \(error.localizedDescription)")
            }
            
            isCheckingAuth = false
        }
    }
    
    /// Logout user and return to login screen
    func logout() async {
        do {
            try await AuthService.shared.logout()
            print("✅ Logout successful")
        } catch {
            print("⚠️ Logout error: \(error)")
            // Clear local data even if API call fails
        }
        
        // Reset state
        isAuthenticated = false
        shouldShowOnboarding = false
        userProfile = nil
    }
    
    /// Refresh user profile from backend
    func refreshUserProfile() async {
        do {
            let profile = try await AuthService.shared.getUserProfile()
            userProfile = profile
            
            // Update shouldShowOnboarding based on the refreshed profile
            if profile.hasCompletedSetup ?? false {
                shouldShowOnboarding = false
                print("✅ Setup completed - hiding onboarding")
            } else {
                shouldShowOnboarding = true
                print("⚠️ Setup not completed - showing onboarding")
            }
            
            print("✅ User profile refreshed successfully")
            print("   Has completed setup: \(profile.hasCompletedSetup)")
            print("   Should show onboarding: \(shouldShowOnboarding)")
        } catch {
            print("⚠️ Error refreshing profile: \(error)")
        }
    }
}

