//
//  CompleteOnboardingViewModel.swift
//  MOVIQ
//
//  Created on November 10, 2025.
//  ViewModel pour gérer TOUTES les données d'onboarding

import SwiftUI

@MainActor
class CompleteOnboardingViewModel: ObservableObject {
    // MARK: - Profile Information
    @Published var dateOfBirth = Calendar.current.date(byAdding: .year, value: -18, to: Date()) ?? Date()
    @Published var gender: String = "boy"
    @Published var bio: String = ""
    @Published var username: String = ""
    
    // MARK: - ⭐ Additional Data
    @Published var country: String = ""
    @Published var selectedLanguages: Set<String> = ["English"]
    @Published var selectedGenres: Set<MovieGenre> = []
    @Published var watchFrequency: String = "Weekly"
    
    // MARK: - UI State
    @Published var currentStep: Int = 0
    @Published var navigateToWelcome = false
    @Published var isSaving = false
    @Published var saveError: String? = nil
    @Published var showError = false
    @Published var showSuccess = false
    @Published var errorMessage: String?
    
    // Total steps for progress
    let totalSteps = 4
    
    init(username: String = "") {
        self.username = username
    }
    
    // MARK: - Computed Properties
    var progress: Double {
        Double(currentStep + 1) / Double(totalSteps)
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
        isOldEnough && !gender.isEmpty && !selectedGenres.isEmpty
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: dateOfBirth)
    }
    
    var dateOfBirthFormatted: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: dateOfBirth)
    }
    
    var selectedLanguagesList: String {
        Array(selectedLanguages).sorted().joined(separator: ", ")
    }
    
    var selectedGenresList: String {
        selectedGenres.map { $0.rawValue }.sorted().joined(separator: ", ")
    }
    
    var canSkipCurrentStep: Bool {
        currentStep != 1
    }
    
    // MARK: - Validation per Step
    func isValid(forStep step: Int) -> Bool {
        switch step {
        case 0:
            return isOldEnough && !gender.isEmpty
        case 1:
            return !selectedGenres.isEmpty
        case 2:
            return !selectedLanguages.isEmpty
        case 3:
            return !watchFrequency.isEmpty
        default:
            return false
        }
    }
    
    // MARK: - Genre Toggle
    func toggleGenre(_ genre: MovieGenre) {
        if selectedGenres.contains(genre) {
            selectedGenres.remove(genre)
        } else {
            selectedGenres.insert(genre)
        }
    }
    
    // MARK: - Language Toggle
    func toggleLanguage(_ language: String) {
        if selectedLanguages.contains(language) {
            selectedLanguages.remove(language)
        } else {
            selectedLanguages.insert(language)
        }
    }
    
    // MARK: - Save ALL User Data to Backend
    func saveCompleteUserData() async throws {
        guard isFormValid else {
            errorMessage = "Please complete all required fields"
            showError = true
            return
        }
        
        isSaving = true
        saveError = nil
        
        let dateFormatter = ISO8601DateFormatter()
        let dateString = dateFormatter.string(from: dateOfBirth)
        let genderValue = gender.lowercased() == "girl" ? "girl" : "boy"
        
        do {
            let completeProfile = CompleteUserProfile(
                dateOfBirth: dateString,
                gender: genderValue,
                bio: bio.isEmpty ? nil : bio,
                country: country.isEmpty ? nil : country,
                preferredLanguages: Array(selectedLanguages),
                favoriteGenres: selectedGenres.map { $0.rawValue },
                watchFrequency: watchFrequency
            )
            
            print("🎯 DEBUG - Before sending to AuthService:")
            print("   - selectedLanguages: \(selectedLanguages)")
            print("   - selectedGenres: \(selectedGenres)")
            print("   - preferredLanguages in profile: \(completeProfile.preferredLanguages)")
            print("   - favoriteGenres in profile: \(completeProfile.favoriteGenres)")
            
            print("📤 Saving COMPLETE user profile...")
            try await AuthService.shared.updateCompleteUserProfile(completeProfile)
            
            print("✅ Complete profile saved successfully!")
            print("   - Date of Birth: \(dateString)")
            print("   - Gender: \(genderValue)")
            print("   - Bio: \(bio.isEmpty ? "None" : bio)")
            print("   - Country: \(country.isEmpty ? "None" : country)")
            print("   - Languages: \(selectedLanguagesList)")
            print("   - Genres: \(selectedGenresList)")
            print("   - Watch Frequency: \(watchFrequency)")
            
            try await Task.sleep(nanoseconds: 500_000_000)
            showSuccess = true
            
        } catch APIError.httpError(let code) {
            errorMessage = "Server error (\(code)). Please try again."
            showError = true
            print("❌ Server error: \(code)")
        } catch {
            errorMessage = "Failed to save profile: \(error.localizedDescription)"
            showError = true
            print("❌ Error: \(error)")
        }
        
        isSaving = false
    }
}
