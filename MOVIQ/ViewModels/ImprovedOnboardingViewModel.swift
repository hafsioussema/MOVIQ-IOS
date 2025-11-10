//
//  ImprovedOnboardingViewModel.swift
//  MOVIQ
//
//  Created on November 10, 2025.
//  ViewModel pour l'onboarding amélioré avec collecte de données

import SwiftUI
import Foundation

@MainActor
class ImprovedOnboardingViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var currentStep: Int = 0
    @Published var isSaving: Bool = false
    @Published var errorMessage: String?
    @Published var onboardingCompleted: Bool = false
    
    // Step 1: Informations personnelles
    @Published var dateOfBirth: Date = Calendar.current.date(byAdding: .year, value: -18, to: Date()) ?? Date()
    @Published var gender: String = "Male"
    
    // Step 2: Préférences de films
    @Published var selectedGenres: Set<MovieGenre> = []
    @Published var watchFrequency: String = "Weekly"
    
    // Step 3: Langues et pays
    @Published var country: String = ""
    @Published var selectedLanguages: Set<String> = ["English"]
    
    // Step 4: Profil
    @Published var bio: String = ""
    @Published var profileImage: UIImage?
    
    // User data
    let username: String
    let totalSteps = 4
    
    // MARK: - Computed Properties
    var isLastStep: Bool {
        currentStep == totalSteps - 1
    }
    
    var progress: Double {
        Double(currentStep + 1) / Double(totalSteps)
    }
    
    var isOldEnough: Bool {
        let calendar = Calendar.current
        let ageComponents = calendar.dateComponents([.year], from: dateOfBirth, to: Date())
        return (ageComponents.year ?? 0) >= 13
    }
    
    var canProceed: Bool {
        switch currentStep {
        case 0:
            // Step 1: Date de naissance et genre requis
            return isOldEnough && !gender.isEmpty
        case 1:
            // Step 2: Au moins 1 genre sélectionné
            return !selectedGenres.isEmpty
        case 2:
            // Step 3: Optionnel, peut toujours procéder
            return true
        case 3:
            // Step 4: Optionnel, peut toujours procéder
            return true
        default:
            return false
        }
    }
    
    var canSkipCurrentStep: Bool {
        // On peut skip les étapes 2, 3, et 4
        currentStep >= 1
    }
    
    // MARK: - Initializer
    init(username: String) {
        self.username = username
    }
    
    // MARK: - Navigation Methods
    func nextStep() {
        if currentStep < totalSteps - 1 {
            currentStep += 1
        }
    }
    
    func previousStep() {
        if currentStep > 0 {
            currentStep -= 1
        }
    }
    
    // MARK: - Selection Methods
    func toggleGenre(_ genre: MovieGenre) {
        if selectedGenres.contains(genre) {
            selectedGenres.remove(genre)
        } else {
            selectedGenres.insert(genre)
        }
    }
    
    func toggleLanguage(_ language: String) {
        if selectedLanguages.contains(language) {
            selectedLanguages.remove(language)
        } else {
            selectedLanguages.insert(language)
        }
    }
    
    // MARK: - Save Data
    func completeOnboarding() async {
        isSaving = true
        errorMessage = nil
        
        do {
            // Format date as ISO string
            let dateFormatter = ISO8601DateFormatter()
            let dateString = dateFormatter.string(from: dateOfBirth)
            
            // Convert gender to backend format (boy/girl)
            let genderValue = gender.lowercased() == "female" ? "girl" : "boy"
            
            // Appeler l'API pour sauvegarder les données de base (date, gender, bio)
            try await AuthService.shared.updateUserProfile(
                dateOfBirth: dateString,
                gender: genderValue,
                bio: bio.isEmpty ? nil : bio
            )
            
            // Sauvegarder les préférences localement pour usage futur
            savePreferencesLocally()
            
            // Marquer comme complété
            onboardingCompleted = true
            
            print("✅ Onboarding data saved successfully!")
            
        } catch APIError.httpError(let code) {
            errorMessage = "Server error (\(code)). Please try again."
            print("❌ HTTP Error \(code) saving onboarding data")
        } catch {
            errorMessage = "Failed to save your data. Please try again."
            print("❌ Error saving onboarding data: \(error.localizedDescription)")
        }
        
        isSaving = false
    }
    
    // Sauvegarder les préférences additionnelles localement (genres, langues, etc.)
    private func savePreferencesLocally() {
        let defaults = UserDefaults.standard
        
        // Sauvegarder les genres favoris
        defaults.set(Array(selectedGenres.map { $0.rawValue }), forKey: "favoriteGenres")
        
        // Sauvegarder la fréquence de visionnage
        defaults.set(watchFrequency, forKey: "watchFrequency")
        
        // Sauvegarder le pays
        if !country.isEmpty {
            defaults.set(country, forKey: "userCountry")
        }
        
        // Sauvegarder les langues préférées
        defaults.set(Array(selectedLanguages), forKey: "preferredLanguages")
        
        isSaving = false
    }
}
