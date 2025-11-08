import SwiftUI
import PhotosUI

@MainActor
class WelcomeViewModel: ObservableObject {
    @Published var onboardingData: OnboardingData
    @Published var avatarImage: UIImage? = nil

    init(data: OnboardingData) {
        self.onboardingData = data
    }

    // 🧠 Génération dynamique de l'URL d'avatar
    var avatarURL: URL {
        let gender = onboardingData.gender.lowercased() == "female" ? "girl" : "boy"
        let encodedName = onboardingData.fullName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "user"
        return URL(string: "https://avatar.iran.liara.run/public/\(gender)?username=\(encodedName)")!
    }

    // 📸 Mise à jour après upload
    func updateAvatar(with image: UIImage?) {
        self.avatarImage = image
    }
}
