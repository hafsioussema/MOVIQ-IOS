//
//  ImprovedOnboardingView.swift
//  MOVIQ
//
//  Created on November 10, 2025.
//  Tutorial onboarding efficace pour collecter les données utilisateur

import SwiftUI
import AVKit

struct ImprovedOnboardingView: View {
    @StateObject private var viewModel: ImprovedOnboardingViewModel
    @EnvironmentObject var appViewModel: AppViewModel
    
    init(username: String = "") {
        _viewModel = StateObject(wrappedValue: ImprovedOnboardingViewModel(username: username))
    }
    
    var body: some View {
        ZStack {
            // 🎥 Fond vidéo
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            // 🌫️ Overlay
            Color.black.opacity(0.5)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 📊 Progress Bar
                ProgressView(value: viewModel.progress, total: 1.0)
                    .progressViewStyle(LinearProgressViewStyle(tint: .primaryPurple))
                    .padding(.horizontal, 40)
                    .padding(.top, 60)
                
                Text("Step \(viewModel.currentStep + 1) of \(viewModel.totalSteps)")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
                    .padding(.top, 8)
                
                Spacer()
                
                // 🔄 Contenu des étapes
                TabView(selection: $viewModel.currentStep) {
                    // Step 1: Informations personnelles
                    personalInfoStep()
                        .tag(0)
                    
                    // Step 2: Préférences de films
                    moviePreferencesStep()
                        .tag(1)
                    
                    // Step 3: Langues et pays
                    languageCountryStep()
                        .tag(2)
                    
                    // Step 4: Bio et photo de profil
                    profileStep()
                        .tag(3)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .animation(.easeInOut, value: viewModel.currentStep)
                
                Spacer()
                
                // 🎯 Boutons de navigation
                HStack(spacing: 16) {
                    // Bouton Retour
                    if viewModel.currentStep > 0 {
                        Button(action: {
                            withAnimation {
                                viewModel.previousStep()
                            }
                        }) {
                            HStack {
                                Image(systemName: "arrow.left")
                                Text("Back")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.vertical, 16)
                            .padding(.horizontal, 24)
                            .background(Color.white.opacity(0.2))
                            .cornerRadius(25)
                        }
                    }
                    
                    Spacer()
                    
                    // Bouton Skip (optionnel sur certaines étapes)
                    if viewModel.canSkipCurrentStep {
                        Button(action: {
                            withAnimation {
                                viewModel.nextStep()
                            }
                        }) {
                            Text("Skip")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.6))
                                .padding(.horizontal, 16)
                        }
                    }
                    
                    // Bouton Suivant/Terminer
                    Button(action: {
                        if viewModel.isLastStep {
                            Task {
                                await viewModel.completeOnboarding()
                                if viewModel.onboardingCompleted {
                                    appViewModel.shouldShowOnboarding = false
                                }
                            }
                        } else {
                            withAnimation {
                                viewModel.nextStep()
                            }
                        }
                    }) {
                        HStack(spacing: 8) {
                            Text(viewModel.isLastStep ? "Finish" : "Next")
                                .font(.headline)
                            
                            if viewModel.isSaving {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Image(systemName: viewModel.isLastStep ? "checkmark.circle.fill" : "arrow.right")
                            }
                        }
                        .foregroundColor(.white)
                        .padding(.vertical, 16)
                        .padding(.horizontal, 32)
                        .background(
                            LinearGradient(
                                colors: [Color.primaryPurple, Color.purple.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .cornerRadius(25)
                        .shadow(color: .primaryPurple.opacity(0.5), radius: 10, y: 4)
                    }
                    .disabled(!viewModel.canProceed || viewModel.isSaving)
                    .opacity(viewModel.canProceed ? 1 : 0.5)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 50)
            }
        }
        .alert("Error", isPresented: Binding<Bool>(
            get: { viewModel.errorMessage != nil },
            set: { _ in viewModel.errorMessage = nil }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
    
    // MARK: - Step 1: Informations personnelles
    @ViewBuilder
    private func personalInfoStep() -> some View {
        VStack(spacing: 24) {
            // Icon
            Image(systemName: "person.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.primaryPurple)
                .padding(.bottom, 8)
            
            Text("Personal Information")
                .font(.title2.bold())
                .foregroundColor(.white)
            
            Text("Tell us a bit about yourself")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.7))
                .padding(.bottom, 16)
            
            // Date de naissance
            VStack(alignment: .leading, spacing: 8) {
                Text("Date of Birth *")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
                
                DatePicker(
                    "",
                    selection: $viewModel.dateOfBirth,
                    in: ...Date(),
                    displayedComponents: .date
                )
                .datePickerStyle(.compact)
                .labelsHidden()
                .accentColor(.primaryPurple)
                .padding()
                .background(Color.white.opacity(0.15))
                .cornerRadius(12)
                
                if !viewModel.isOldEnough {
                    Text("⚠️ You must be at least 13 years old")
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }
            .padding(.horizontal, 24)
            
            // Genre
            VStack(alignment: .leading, spacing: 8) {
                Text("Gender *")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
                
                Picker("Gender", selection: $viewModel.gender) {
                    Text("Male").tag("Male")
                    Text("Female").tag("Female")
                    Text("Other").tag("Other")
                    Text("Prefer not to say").tag("Prefer not to say")
                }
                .pickerStyle(SegmentedPickerStyle())
                .background(Color.white.opacity(0.15))
                .cornerRadius(12)
            }
            .padding(.horizontal, 24)
        }
        .padding(.vertical, 32)
    }
    
    // MARK: - Step 2: Préférences de films
    @ViewBuilder
    private func moviePreferencesStep() -> some View {
        ScrollView {
            VStack(spacing: 24) {
                // Icon
                Image(systemName: "film.stack.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.primaryPurple)
                    .padding(.bottom, 8)
                
                Text("Movie Preferences")
                    .font(.title2.bold())
                    .foregroundColor(.white)
                
                Text("What kind of movies do you love?")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
                    .padding(.bottom, 16)
                
                // Genres favoris
                VStack(alignment: .leading, spacing: 12) {
                    Text("Favorite Genres *")
                        .font(.subheadline.bold())
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                    
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(MovieGenre.allCases, id: \.self) { genre in
                            GenreButton(
                                genre: genre,
                                isSelected: viewModel.selectedGenres.contains(genre),
                                action: {
                                    viewModel.toggleGenre(genre)
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 24)
                }
                
                // Fréquence de visionnage
                VStack(alignment: .leading, spacing: 12) {
                    Text("How often do you watch movies?")
                        .font(.subheadline.bold())
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                    
                    Picker("Frequency", selection: $viewModel.watchFrequency) {
                        Text("Daily").tag("Daily")
                        Text("Weekly").tag("Weekly")
                        Text("Monthly").tag("Monthly")
                        Text("Rarely").tag("Rarely")
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(.horizontal, 24)
                    .background(Color.white.opacity(0.15))
                    .cornerRadius(12)
                    .padding(.horizontal, 24)
                }
            }
            .padding(.vertical, 32)
        }
    }
    
    // MARK: - Step 3: Langues et pays
    @ViewBuilder
    private func languageCountryStep() -> some View {
        VStack(spacing: 24) {
            // Icon
            Image(systemName: "globe")
                .font(.system(size: 60))
                .foregroundColor(.primaryPurple)
                .padding(.bottom, 8)
            
            Text("Language & Location")
                .font(.title2.bold())
                .foregroundColor(.white)
            
            Text("Personalize your content")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.7))
                .padding(.bottom, 16)
            
            // Pays
            VStack(alignment: .leading, spacing: 8) {
                Text("Country")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
                
                TextField("Select your country", text: $viewModel.country)
                    .padding()
                    .background(Color.white.opacity(0.15))
                    .cornerRadius(12)
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 24)
            
            // Langues préférées
            VStack(alignment: .leading, spacing: 12) {
                Text("Preferred Languages")
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(["English", "French", "Spanish", "German", "Arabic", "Chinese"], id: \.self) { language in
                        LanguageButton(
                            language: language,
                            isSelected: viewModel.selectedLanguages.contains(language),
                            action: {
                                viewModel.toggleLanguage(language)
                            }
                        )
                    }
                }
                .padding(.horizontal, 24)
            }
        }
        .padding(.vertical, 32)
    }
    
    // MARK: - Step 4: Bio et profil
    @ViewBuilder
    private func profileStep() -> some View {
        VStack(spacing: 24) {
            // Icon
            Image(systemName: "person.text.rectangle.fill")
                .font(.system(size: 60))
                .foregroundColor(.primaryPurple)
                .padding(.bottom, 8)
            
            Text("Complete Your Profile")
                .font(.title2.bold())
                .foregroundColor(.white)
            
            Text("Add a bio and profile picture")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.7))
                .padding(.bottom, 16)
            
            // Photo de profil (placeholder)
            Button(action: {
                // TODO: Implémenter sélection photo
                print("Select profile photo")
            }) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.15))
                        .frame(width: 100, height: 100)
                    
                    if let profileImage = viewModel.profileImage {
                        Image(uiImage: profileImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 100, height: 100)
                            .clipShape(Circle())
                    } else {
                        VStack(spacing: 4) {
                            Image(systemName: "camera.fill")
                                .font(.title2)
                            Text("Add Photo")
                                .font(.caption)
                        }
                        .foregroundColor(.white.opacity(0.7))
                    }
                }
            }
            
            // Bio
            VStack(alignment: .leading, spacing: 8) {
                Text("Bio (Optional)")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
                
                TextEditor(text: $viewModel.bio)
                    .frame(height: 100)
                    .padding(8)
                    .background(Color.white.opacity(0.15))
                    .cornerRadius(12)
                    .foregroundColor(.white)
                    .scrollContentBackground(.hidden)
            }
            .padding(.horizontal, 24)
            
            // Username display
            Text("Welcome, @\(viewModel.username)")
                .font(.headline)
                .foregroundColor(.primaryPurple)
        }
        .padding(.vertical, 32)
    }
}

// MARK: - Genre Button Component
struct GenreButton: View {
    let genre: MovieGenre
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: genre.icon)
                    .font(.system(size: 16))
                Text(genre.rawValue)
                    .font(.subheadline)
            }
            .foregroundColor(isSelected ? .white : .white.opacity(0.7))
            .padding(.vertical, 12)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity)
            .background(
                isSelected ?
                LinearGradient(
                    colors: [Color.primaryPurple, Color.purple.opacity(0.7)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ) :
                LinearGradient(
                    colors: [Color.white.opacity(0.15), Color.white.opacity(0.1)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.primaryPurple : Color.clear, lineWidth: 2)
            )
        }
    }
}

// MARK: - Language Button Component
struct LanguageButton: View {
    let language: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(language)
                .font(.subheadline)
                .foregroundColor(isSelected ? .white : .white.opacity(0.7))
                .padding(.vertical, 12)
                .padding(.horizontal, 16)
                .frame(maxWidth: .infinity)
                .background(
                    isSelected ?
                    LinearGradient(
                        colors: [Color.primaryPurple, Color.purple.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ) :
                    LinearGradient(
                        colors: [Color.white.opacity(0.15), Color.white.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isSelected ? Color.primaryPurple : Color.clear, lineWidth: 2)
                )
        }
    }
}

// MARK: - Movie Genre Enum
enum MovieGenre: String, CaseIterable {
    case action = "Action"
    case comedy = "Comedy"
    case drama = "Drama"
    case horror = "Horror"
    case scifi = "Sci-Fi"
    case romance = "Romance"
    case thriller = "Thriller"
    case animation = "Animation"
    
    var icon: String {
        switch self {
        case .action: return "bolt.fill"
        case .comedy: return "face.smiling"
        case .drama: return "theater.masks"
        case .horror: return "moon.stars.fill"
        case .scifi: return "sparkles"
        case .romance: return "heart.fill"
        case .thriller: return "exclamationmark.triangle.fill"
        case .animation: return "paintbrush.fill"
        }
    }
}

#Preview {
    ImprovedOnboardingView()
        .environmentObject(AppViewModel())
}
