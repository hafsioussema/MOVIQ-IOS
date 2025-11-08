import SwiftUI
import PhotosUI

@MainActor
class WelcomeViewModel: ObservableObject {
    @Published var onboardingData: OnboardingData
    @Published var avatarImage: UIImage? = nil
    @Published var isUploadingAvatar = false
    @Published var isCompletingSetup = false
    @Published var uploadError: String? = nil
    @Published var navigateToHome = false
    @Published var hasUploadedAvatar = false

    init(data: OnboardingData) {
        self.onboardingData = data
    }

    // 🧠 Génération dynamique de l'URL d'avatar
    var avatarURL: URL {
        let gender = onboardingData.gender.lowercased() == "female" ? "girl" : "boy"
        let encodedName = onboardingData.username.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "user"
        return URL(string: "https://avatar.iran.liara.run/public/\(gender)?username=\(encodedName)")!
    }

    // 📸 Mise à jour après upload
    func updateAvatar(with image: UIImage?) {
        self.avatarImage = image
    }
    
    // 📤 Upload avatar to backend
    func uploadAvatarToBackend() async {
        guard let image = avatarImage else {
            print("⚠️ No avatar image to upload")
            return
        }
        
        isUploadingAvatar = true
        uploadError = nil
        
        do {
            // Compress image to JPEG
            guard let imageData = image.jpegData(compressionQuality: 0.7) else {
                uploadError = "Failed to process image"
                isUploadingAvatar = false
                return
            }
            
            print("📤 Uploading avatar to backend...")
            let _ = try await AuthService.shared.uploadAvatar(imageData: imageData)
            
            print("✅ Avatar uploaded successfully")
            hasUploadedAvatar = true
            
        } catch APIError.httpError(let code) {
            uploadError = "Server error (\(code)). Could not upload avatar."
            print("❌ Upload failed with HTTP error: \(code)")
        } catch {
            uploadError = "Network error. Could not upload avatar."
            print("❌ Upload failed: \(error.localizedDescription)")
        }
        
        isUploadingAvatar = false
    }
    
    // ✅ Complete setup and navigate to home
    func completeSetupAndNavigate() async {
        isCompletingSetup = true
        uploadError = nil
        
        // Upload avatar if user has selected one
        if avatarImage != nil && !hasUploadedAvatar {
            await uploadAvatarToBackend()
        }
        
        // Complete setup
        do {
            print("📤 Completing user setup...")
            try await AuthService.shared.completeSetup()
            
            print("✅ Setup completed - navigating to Home")
            navigateToHome = true
            
        } catch APIError.httpError(let code) {
            uploadError = "Server error (\(code)). Could not complete setup."
            print("❌ Setup failed with HTTP error: \(code)")
        } catch {
            uploadError = "Network error. Could not complete setup."
            print("❌ Setup failed: \(error.localizedDescription)")
        }
        
        isCompletingSetup = false
    }
}
