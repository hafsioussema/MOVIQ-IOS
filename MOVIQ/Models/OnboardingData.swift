import Foundation

// MARK: - User Onboarding Page (for user data collection after login)
struct OnboardingPage: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let imageName: String?
}

// User data collection onboarding pages (shown after login if profile incomplete)
let onboardingPages = [
    OnboardingPage(
        title: "Complete Your Profile",
        subtitle: "Let's personalize your MOVIQ experience with a few details.",
        imageName: nil
    ),
    OnboardingPage(
        title: "Tell Us About You",
        subtitle: "Help us understand your preferences to provide better recommendations.",
        imageName: nil
    ),
    OnboardingPage(
        title: "Almost There!",
        subtitle: "Just a few more details and you're ready to explore the cinema world.",
        imageName: nil
    )
]

// MARK: - User Data Model
struct OnboardingData {
    let username: String
    let gender: String
    let dateOfBirth: Date
    let bio: String?

    // Calcul automatique de l'âge
    var age: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year], from: dateOfBirth, to: Date())
        return components.year ?? 0
    }
}
