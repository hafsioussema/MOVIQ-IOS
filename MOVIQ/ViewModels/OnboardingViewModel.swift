import SwiftUI

@MainActor
class OnboardingViewModel: ObservableObject {
    @Published var currentPage = 0
    @Published var dateOfBirth = Date()
    @Published var gender: String = ""
    @Published var bio: String = ""
    @Published var fullName: String = ""  // 👈 ajouté
    @Published var navigateToWelcome = false  // 👈 ajouté

    var isLastPage: Bool {
        currentPage == onboardingPages.count - 1
    }

    var age: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year], from: dateOfBirth, to: Date())
        return components.year ?? 0
    }

    var isOldEnough: Bool {
        age >= 13
    }

    var isFormValid: Bool {
        isOldEnough && !gender.isEmpty
    }

    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: dateOfBirth)
    }

    func nextPage() {
        if currentPage < onboardingPages.count - 1 {
            currentPage += 1
        }
    }
}
