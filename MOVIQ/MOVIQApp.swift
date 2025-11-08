import SwiftUI  // ← OBLIGATOIRE

@main
struct MOVIQApp: App {
    @AppStorage("hasSeenOnboarding") var hasSeenOnboarding = false

    var body: some Scene {
        WindowGroup {
            if hasSeenOnboarding {
                SplashView()
            } else {
                OnboardingView()
            }
        }
    }
}
