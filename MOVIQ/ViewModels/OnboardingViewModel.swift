import SwiftUI

@MainActor
class OnboardingViewModel: ObservableObject {
    @Published var currentPage = 0
    @Published var dateOfBirth = Date()
    @Published var gender: String = ""
    @Published var bio: String = ""
    @Published var username: String = ""
    @Published var navigateToWelcome = false
    @Published var isSaving = false
    @Published var saveError: String? = nil
    
    
    init(username: String = "") {
        self.username = username
    }

    // MARK: - Logic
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

    // MARK: - Save User to Backend via NestJS API
    func saveUserData() async {
        guard isFormValid else { return }

        isSaving = true
        saveError = nil

        // Format date as ISO string
        let dateFormatter = ISO8601DateFormatter()
        let dateString = dateFormatter.string(from: dateOfBirth)
        
        // Convert gender to backend format (boy/girl)
        let genderValue = gender.lowercased() == "female" ? "girl" : "boy"

        do {
            // Send PATCH /user/me with profile data
            try await AuthService.shared.updateUserProfile(
                dateOfBirth: dateString,
                gender: genderValue,
                bio: bio.isEmpty ? nil : bio
            )
            
            print("✅ User profile data successfully saved to backend.")
            print("   Gender: \(genderValue)")
            print("   Date of Birth: \(dateString)")
            print("   Bio: \(bio.isEmpty ? "None" : bio)")
            
            // Wait a moment to ensure backend has processed the update
            try await Task.sleep(500)
            
            // Trigger navigation
            navigateToWelcome = true
            
        } catch APIError.httpError(let code) {
            saveError = "Server error (\(code)). Please try again."
            print("❌ Server error: \(code)")
        } catch {
            print("❌ Network error: \(error.localizedDescription)")
            saveError = "Network error. Please check your connection."
        }

        isSaving = false
    }
}
