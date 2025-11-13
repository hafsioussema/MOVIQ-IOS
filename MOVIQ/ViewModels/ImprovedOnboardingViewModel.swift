//
//  ImprovedOnboardingViewModel.swift
//  MOVIQ
//
//  Created on November 10, 2025.
//  ViewModel pour l'onboarding amélioré avec collecte de données

import SwiftUI
import Foundation
import UIKit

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
    @Published var watchFrequency: String = ""
    
    // Step 3: Langues et pays
    @Published var country: String = ""
    @Published var selectedLanguages: Set<String> = ["English"]
    
    // Step 4: Profil
    @Published var bio: String = ""
    @Published var profileImage: UIImage?
    @Published var isUploadingAvatar: Bool = false
    @Published var avatarUploadError: String?
    
    // User data
    let username: String
    let totalSteps = 5
    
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
            // Step 4: Fréquence de visionnage obligatoire
            return !watchFrequency.isEmpty
        case 4:
            // Step 5: Optionnel, peut toujours procéder
            return true
        default:
            return false
        }
    }
    
    var canSkipCurrentStep: Bool {
        // Toutes les étapes sauf la première peuvent être passées (aligné sur Android)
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
        avatarUploadError = nil
        
        do {
            // Format date as yyyy-MM-dd to align with backend expectations
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy-MM-dd"
            let dateString = dateFormatter.string(from: dateOfBirth)
            
            // Convert gender to backend format (boy/girl/other)
            let genderValue: String
            switch gender.lowercased() {
            case "female", "girl", "woman":
                genderValue = "girl"
            case "male", "boy", "man":
                genderValue = "boy"
            default:
                genderValue = "other"
            }
            
            // Préparer les préférences pour l'API
            let profilePayload = CompleteUserProfile(
                dateOfBirth: dateString,
                gender: genderValue,
                bio: bio.isEmpty ? nil : bio,
                country: country.isEmpty ? nil : country,
                preferredLanguages: Array(selectedLanguages).sorted(),
                favoriteGenres: Array(selectedGenres.map { $0.rawValue }).sorted(),
                watchFrequency: watchFrequency.isEmpty ? nil : watchFrequency
            )
            
            // Appeler l'API pour sauvegarder toutes les données du profil
            try await AuthService.shared.updateCompleteUserProfile(profilePayload)
            
            // Upload avatar si une image a été choisie
            if let image = profileImage, let imageData = image.jpegData(compressionQuality: 0.8) {
                isUploadingAvatar = true
                do {
                    _ = try await AuthService.shared.uploadAvatar(imageData: imageData)
                    print("✅ Avatar uploaded successfully during onboarding")
                } catch APIError.httpError(let code) {
                    let message = "Failed to upload avatar (HTTP \(code))."
                    avatarUploadError = message
                    print("⚠️ \(message)")
                } catch {
                    avatarUploadError = "Failed to upload avatar. Please try again later."
                    print("⚠️ Avatar upload error: \(error.localizedDescription)")
                }
                isUploadingAvatar = false
            } else if profileImage != nil {
                avatarUploadError = "Unable to prepare the selected image for upload."
                print("⚠️ Failed to convert selected image to JPEG data.")
            }
            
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
    }
}
