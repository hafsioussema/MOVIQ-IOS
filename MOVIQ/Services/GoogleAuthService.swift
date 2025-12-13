import Foundation
import AuthenticationServices

/// Service to handle Google OAuth authentication
class GoogleAuthService: NSObject, ObservableObject {
    static let shared = GoogleAuthService()
    
    @Published var isAuthenticating = false
    @Published var authError: String?
    
    private var authSession: ASWebAuthenticationSession?
    private var authContinuation: CheckedContinuation<String, Error>?
    
    private override init() {
        super.init()
    }
    
    /// Initiate Google OAuth flow
    /// Returns the authorization code received from backend
    @MainActor
    func initiateGoogleLogin() async throws -> String {
        isAuthenticating = true
        authError = nil
        
        guard let baseURL = URL(string: APIService.shared.baseURL) else {
            isAuthenticating = false
            throw GoogleAuthError.invalidURL
        }
        
        // Build Google auth URL with redirect_uri parameter
        let redirectURI = "moviq://auth/google/callback"
        guard var components = URLComponents(url: baseURL.appendingPathComponent("/auth/google"), resolvingAgainstBaseURL: false) else {
            isAuthenticating = false
            throw GoogleAuthError.invalidURL
        }
        
        components.queryItems = [
            URLQueryItem(name: "redirect_uri", value: redirectURI)
        ]
        
        guard let authURL = components.url else {
            isAuthenticating = false
            throw GoogleAuthError.invalidURL
        }
        
        print("🔐 Initiating Google OAuth...")
        print("   Auth URL: \(authURL.absoluteString)")
        print("   Redirect URI: \(redirectURI)")
        
        return try await withCheckedThrowingContinuation { continuation in
            self.authContinuation = continuation
            
            // Create authentication session
            authSession = ASWebAuthenticationSession(
                url: authURL,
                callbackURLScheme: "moviq"
            ) { [weak self] callbackURL, error in
                guard let self = self else { return }
                
                Task { @MainActor in
                    self.isAuthenticating = false
                    
                    if let error = error {
                        if (error as NSError).code == ASWebAuthenticationSessionError.canceledLogin.rawValue {
                            print("⚠️ User cancelled Google authentication")
                            self.authError = "Authentication cancelled"
                            continuation.resume(throwing: GoogleAuthError.cancelled)
                        } else {
                            print("❌ Authentication error: \(error)")
                            self.authError = error.localizedDescription
                            continuation.resume(throwing: GoogleAuthError.authFailed(error.localizedDescription))
                        }
                        return
                    }
                    
                    guard let callbackURL = callbackURL else {
                        print("❌ No callback URL received")
                        self.authError = "No callback URL"
                        continuation.resume(throwing: GoogleAuthError.noCallbackURL)
                        return
                    }
                    
                    print("✅ Received callback URL: \(callbackURL.absoluteString)")
                    
                    // Extract authorization code from URL
                    guard let code = self.extractAuthCode(from: callbackURL) else {
                        print("❌ Failed to extract authorization code")
                        self.authError = "Invalid callback URL"
                        continuation.resume(throwing: GoogleAuthError.invalidCallback)
                        return
                    }
                    
                    print("✅ Authorization code extracted: \(code.prefix(20))...")
                    continuation.resume(returning: code)
                }
            }
            
            authSession?.presentationContextProvider = self
            authSession?.prefersEphemeralWebBrowserSession = true
            
            if !(authSession?.start() ?? false) {
                isAuthenticating = false
                authError = "Failed to start authentication"
                continuation.resume(throwing: GoogleAuthError.sessionStartFailed)
            }
        }
    }
    
    /// Extract authorization code from callback URL
    private func extractAuthCode(from url: URL) -> String? {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            return nil
        }
        
        // Look for code parameter: moviq://auth/google/callback?code=xxx
        return components.queryItems?.first(where: { $0.name == "code" })?.value
    }
    
    /// Exchange authorization code for access tokens
    func exchangeCodeForTokens(code: String) async throws -> LoginResponse {
        print("📤 Exchanging authorization code for tokens...")
        
        guard let url = URL(string: APIService.shared.baseURL + "/auth/google/exchange-code?code=\(code)") else {
            throw GoogleAuthError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.networkError(NSError(domain: "", code: -1))
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            print("❌ Token exchange failed with status: \(httpResponse.statusCode)")
            if let responseString = String(data: data, encoding: .utf8) {
                print("   Response: \(responseString)")
            }
            throw APIError.httpError(httpResponse.statusCode)
        }
        
        let decoder = JSONDecoder()
        let loginResponse = try decoder.decode(LoginResponse.self, from: data)
        
        print("✅ Tokens received successfully")
        print("   User ID: \(loginResponse.userId ?? "nil")")
        print("   Email: \(loginResponse.email ?? "nil")")
        print("   Has completed setup: \(loginResponse.hasCompletedSetup ?? false)")
        
        return loginResponse
    }
}

// MARK: - ASWebAuthenticationPresentationContextProviding
extension GoogleAuthService: ASWebAuthenticationPresentationContextProviding {
    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        // Return the key window
        return UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow } ?? ASPresentationAnchor()
    }
}

// MARK: - Error Types
enum GoogleAuthError: Error, LocalizedError {
    case invalidURL
    case cancelled
    case authFailed(String)
    case noCallbackURL
    case invalidCallback
    case sessionStartFailed
    case tokenExchangeFailed
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid authentication URL"
        case .cancelled:
            return "Authentication cancelled by user"
        case .authFailed(let message):
            return "Authentication failed: \(message)"
        case .noCallbackURL:
            return "No callback URL received"
        case .invalidCallback:
            return "Invalid callback URL format"
        case .sessionStartFailed:
            return "Failed to start authentication session"
        case .tokenExchangeFailed:
            return "Failed to exchange authorization code"
        }
    }
}
