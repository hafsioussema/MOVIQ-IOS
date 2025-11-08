import Foundation

struct OnboardingPage: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let imageName: String?
}

let onboardingPages = [
    OnboardingPage(
        title: "Welcome to MOVIQ",
        subtitle: "Discover and connect with unique talents.",
        imageName: nil
    ),
    OnboardingPage(
        title: "Explore Opportunities",
        subtitle: "Collaborate, learn, and grow your creative journey.",
        imageName: nil
    ),
    OnboardingPage(
        title: "Share Your Story",
        subtitle: "Build your profile and inspire others around the world.",
        imageName: nil
    )
]


struct OnboardingData {
    let fullName: String
    let gender: String
    let dateOfBirth: Date
    let bio: String?

    // Calcul automatique de l’âge
    var age: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year], from: dateOfBirth, to: Date())
        return components.year ?? 0
    }
}
