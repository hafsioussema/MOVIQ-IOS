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
}
