//
//  ImprovedOnboardingView.swift
//  MOVIQ
//
//  Created on November 10, 2025.
//  Tutorial onboarding efficace pour collecter les données utilisateur

import SwiftUI
import AVKit
import PhotosUI
import UIKit

struct ImprovedOnboardingView: View {
    @StateObject private var viewModel: ImprovedOnboardingViewModel
    @EnvironmentObject var appViewModel: AppViewModel
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var isProcessingPhoto = false
    @State private var showCountrySelector = false
    
    private let countryList: [String] = Locale.isoRegionCodes
        .compactMap { Locale.current.localizedString(forRegionCode: $0) }
        .sorted()
    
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
                    
                    // Step 4: Fréquence de visionnage + résumé
                    frequencySummaryStep()
                        .tag(3)
                    
                    // Step 5: Bio et photo de profil
                    profileStep()
                        .tag(4)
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
                                    await appViewModel.refreshUserProfile()
                                    appViewModel.shouldShowOnboarding = false
                                }
                            }
                        } else {
                            withAnimation {
                                viewModel.nextStep()
                            }
                        }
                    }) {
                        let buttonTitle: String = {
                            if viewModel.isLastStep {
                                return "Finish"
                            } else if viewModel.currentStep == viewModel.totalSteps - 2 {
                                return "Complete"
                            } else {
                                return "Next"
                            }
                        }()
                        
                        let buttonIcon: String = {
                            if viewModel.isLastStep {
                                return "checkmark.circle.fill"
                            } else if viewModel.currentStep == viewModel.totalSteps - 2 {
                                return "sparkles"
                            } else {
                                return "arrow.right"
                            }
                        }()
                        
                        HStack(spacing: 8) {
                            Text(buttonTitle)
                                .font(.headline)
                            
                            if viewModel.isSaving {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Image(systemName: buttonIcon)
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
                    .disabled(!viewModel.canProceed || viewModel.isSaving || isProcessingPhoto || viewModel.isUploadingAvatar)
                    .opacity((viewModel.canProceed && !isProcessingPhoto && !viewModel.isUploadingAvatar) ? 1 : 0.5)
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
        ScrollView {
            VStack(spacing: 24) {
                // Icon & title
                VStack(spacing: 8) {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.primaryPurple)
                    
                    Text("Tell Us About You")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("Help us personalize your experience with MOVIQ.")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
                .padding(.top, 12)
                
                // Date of birth card
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 12) {
                        Image(systemName: "calendar")
                            .font(.title2)
                            .foregroundColor(.primaryPurple)
                            .padding(12)
                            .background(Color.white.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Date of Birth *")
                                .font(.headline)
                                .foregroundColor(.white)
                            Text("We use this to tailor recommendations.")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.6))
                        }
                    }
                    
                    DatePicker(
                        "Select your birth date",
                        selection: $viewModel.dateOfBirth,
                        in: ...Date(),
                        displayedComponents: .date
                    )
                    .labelsHidden()
                    .datePickerStyle(.graphical)
                    .tint(.primaryPurple)
                    .background(Color.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    
                    if !viewModel.isOldEnough {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.yellow)
                            Text("You must be at least 13 years old to use MOVIQ.")
                                .font(.caption)
                                .foregroundColor(.yellow)
                        }
                    }
                }
                .padding(20)
                .background(Color.white.opacity(0.12))
                .cornerRadius(20)
                .padding(.horizontal, 24)
                
                // Gender selection card
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 12) {
                        Image(systemName: "figure.stand")
                            .font(.title2)
                            .foregroundColor(.primaryPurple)
                            .padding(12)
                            .background(Color.white.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Gender *")
                                .font(.headline)
                                .foregroundColor(.white)
                            Text("Choose the identity that suits you best.")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.6))
                        }
                    }
                    
                    VStack(spacing: 12) {
                        let genderOptions = [
                            ("Male", "figure.wave"),
                            ("Female", "figure.dress"),
                            ("Other", "person.fill.questionmark"),
                            ("Prefer not to say", "eye.slash")
                        ]
                        
                        ForEach(genderOptions, id: \.0) { option in
                            Button {
                                viewModel.gender = option.0
                            } label: {
                                HStack {
                                    Image(systemName: option.1)
                                        .foregroundColor(.white)
                                    Text(option.0)
                                        .font(.body.weight(.semibold))
                                    Spacer()
                                    if viewModel.gender == option.0 {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.white)
                                    }
                                }
                                .foregroundColor(.white)
                                .padding(.vertical, 14)
                                .padding(.horizontal, 16)
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(
                                            viewModel.gender == option.0 ?
                                                Color.primaryPurple :
                                                Color.white.opacity(0.12)
                                        )
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(
                                            viewModel.gender == option.0 ?
                                                Color.white.opacity(0.9) :
                                                Color.white.opacity(0.15),
                                            lineWidth: viewModel.gender == option.0 ? 2 : 1
                                        )
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(20)
                .background(Color.white.opacity(0.12))
                .cornerRadius(20)
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
        .scrollIndicators(.hidden)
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
                
            }
            .padding(.vertical, 32)
        }
    }
    
    // MARK: - Step 3: Langues et pays
    @ViewBuilder
    private func languageCountryStep() -> some View {
        ScrollView {
            VStack(spacing: 20) {
                Image(systemName: "globe.europe.africa.fill")
                    .font(.system(size: 54))
                    .foregroundColor(.primaryPurple)
                    .padding(.top, 8)
                
                Text("Language & Location")
                    .font(.title2.bold())
                    .foregroundColor(.white)
                
                Text("Choose your preferred language and where you're watching from.")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 8)
                
                // Langues préférées en style boutons
                VStack(alignment: .leading, spacing: 16) {
                    Text("Preferred Languages *")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                        .padding(.bottom, 4)
                    
                    VStack(spacing: 12) {
                        let languages = ["English", "French", "Spanish", "German", "Arabic", "Chinese"]
                        ForEach(languages, id: \.self) { language in
                            Button {
                                viewModel.toggleLanguage(language)
                            } label: {
                                HStack {
                                    Text(language)
                                        .font(.body.weight(.semibold))
                                    Spacer()
                                    if viewModel.selectedLanguages.contains(language) {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.white)
                                    }
                                }
                                .foregroundColor(.white)
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(
                                            viewModel.selectedLanguages.contains(language)
                                                ? Color.primaryPurple
                                                : Color.white.opacity(0.12)
                                        )
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(
                                            viewModel.selectedLanguages.contains(language)
                                                ? Color.white.opacity(0.9)
                                                : Color.white.opacity(0.15),
                                            lineWidth: viewModel.selectedLanguages.contains(language) ? 2 : 1
                                        )
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 24)
                
                // Pays
                VStack(alignment: .leading, spacing: 12) {
                    Text("Country")
                        .font(.subheadline.bold())
                        .foregroundColor(.white.opacity(0.8))
                    
                    Button {
                        showCountrySelector.toggle()
                    } label: {
                        HStack {
                            Text(viewModel.country.isEmpty ? "Select your country" : viewModel.country)
                                .foregroundColor(.white)
                            Spacer()
                            Image(systemName: "chevron.down")
                                .foregroundColor(.white.opacity(0.7))
                        }
                        .padding()
                        .background(Color.white.opacity(0.12))
                        .cornerRadius(14)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.white.opacity(0.15), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 16)
            }
        }
        .scrollIndicators(.hidden)
        .sheet(isPresented: $showCountrySelector) {
            NavigationStack {
                List(countryList, id: \.self) { country in
                    Button(country) {
                        viewModel.country = country
                        showCountrySelector = false
                    }
                }
                .navigationTitle("Select Country")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Close") { showCountrySelector = false }
                    }
                }
            }
        }
        .padding(.vertical, 32)
    }
    
    // MARK: - Step 4: Frequency + Summary
    @ViewBuilder
    private func frequencySummaryStep() -> some View {
        ScrollView {
            VStack(spacing: 24) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.primaryPurple)
                    .padding(.top, 8)
                
                Text("Almost Done!")
                    .font(.title2.bold())
                    .foregroundColor(.white)
                
                Text("How often do you watch movies?")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
                    .padding(.horizontal, 24)
                
                let frequencyOptions = [
                    "Daily",
                    "Few times a week",
                    "Weekly",
                    "Few times a month",
                    "Monthly",
                    "Rarely"
                ]
                
                VStack(spacing: 12) {
                    ForEach(frequencyOptions, id: \.self) { option in
                        Button {
                            viewModel.watchFrequency = option
                        } label: {
                            HStack {
                                Text(option)
                                    .font(.headline)
                                Spacer()
                                if viewModel.watchFrequency == option {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.white)
                                }
                            }
                            .foregroundColor(.white)
                            .padding(.vertical, 16)
                            .padding(.horizontal, 20)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(
                                        viewModel.watchFrequency == option ?
                                            Color.primaryPurple :
                                            Color.white.opacity(0.15)
                                    )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(
                                        viewModel.watchFrequency == option ?
                                            Color.white.opacity(0.9) :
                                            Color.white.opacity(0.2),
                                        lineWidth: viewModel.watchFrequency == option ? 2 : 1
                                    )
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 24)
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("Your Profile Summary")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.bottom, 4)
                    
                    Group {
                        Text("Genres")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                        Text(
                            viewModel.selectedGenres.isEmpty ?
                            "No genres selected yet" :
                            viewModel.selectedGenres
                                .map { $0.rawValue }
                                .sorted()
                                .joined(separator: ", ")
                        )
                        .foregroundColor(.white)
                        
                        Divider().background(Color.white.opacity(0.2))
                        
                        Text("Languages")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                        Text(
                            viewModel.selectedLanguages.isEmpty ?
                            "No languages selected yet" :
                            Array(viewModel.selectedLanguages)
                                .sorted()
                                .joined(separator: ", ")
                        )
                        .foregroundColor(.white)
                        
                        Divider().background(Color.white.opacity(0.2))
                        
                        Text("Country")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                        Text(
                            viewModel.country.isEmpty ?
                            "No country selected" :
                            viewModel.country
                        )
                        .foregroundColor(.white)
                        
                        Divider().background(Color.white.opacity(0.2))
                        
                        Text("Watch Frequency")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                        Text(viewModel.watchFrequency.isEmpty ? "Select an option" : viewModel.watchFrequency)
                            .foregroundColor(.white)
                    }
                }
                .padding(20)
                .frame(maxWidth: .infinity)
                .background(Color.white.opacity(0.08))
                .cornerRadius(20)
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
        .scrollIndicators(.hidden)
    }
    
    // MARK: - Step 5: Profile Photo
    @ViewBuilder
    private func profileStep() -> some View {
        VStack(spacing: 24) {
            // Icon
            Image(systemName: "person.text.rectangle.fill")
                .font(.system(size: 60))
                .foregroundColor(.primaryPurple)
                .padding(.bottom, 8)
            
            Text("Profile Photo")
                .font(.title2.bold())
                .foregroundColor(.white)
            
            Text("Add a profile picture or use the default")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.7))
                .padding(.bottom, 16)
            
            let placeholderURL: URL? = {
                let gender = viewModel.gender.lowercased()
                let slug = gender == "female" ? "girl" : "boy"
                let encodedUsername = viewModel.username.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "user"
                return URL(string: "https://avatar.iran.liara.run/public/\(slug)?username=\(encodedUsername)")
            }()
            
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.15))
                    .frame(width: 140, height: 140)
                    .overlay(
                        Circle()
                            .stroke(Color.primaryPurple.opacity(0.4), lineWidth: 2)
                    )
                    .shadow(color: .black.opacity(0.3), radius: 8, y: 4)
                
                if let image = viewModel.profileImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 130, height: 130)
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.7), lineWidth: 2)
                        )
                } else {
                    AsyncImage(url: placeholderURL) { phase in
                        switch phase {
                        case .success(let loadedImage):
                            loadedImage
                                .resizable()
                                .scaledToFill()
                        case .empty:
                            ProgressView()
                                .tint(.white)
                        default:
                            Image(systemName: "person.fill")
                                .resizable()
                                .scaledToFit()
                                .padding(24)
                                .foregroundColor(.white.opacity(0.7))
                        }
                    }
                    .frame(width: 130, height: 130)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.4), lineWidth: 2)
                    )
                }
                
                if isProcessingPhoto {
                    Circle()
                        .fill(Color.black.opacity(0.45))
                        .frame(width: 140, height: 140)
                    ProgressView()
                        .tint(.white)
                }
            }
            .padding(.bottom, 8)
            
            // Keep placeholder & upload actions
            VStack(spacing: 16) {
                Button {
                    selectedPhoto = nil
                    viewModel.profileImage = nil
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.white)
                        Text("Keep Placeholder")
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        (viewModel.profileImage == nil ? Color.primaryPurple : Color.white.opacity(0.15))
                    )
                    .cornerRadius(14)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
                .disabled(viewModel.isSaving)
                
                PhotosPicker(selection: $selectedPhoto, matching: .images) {
                    HStack(spacing: 10) {
                        Image(systemName: "camera.fill")
                        Text(viewModel.profileImage == nil ? "Upload Photo" : "Change Photo")
                            .font(.headline)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(Color.white.opacity(0.5), lineWidth: 1.5)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(viewModel.profileImage == nil ? Color.clear : Color.primaryPurple.opacity(0.25))
                            )
                    )
                }
                .buttonStyle(.plain)
                .disabled(viewModel.isSaving)
                .onChange(of: selectedPhoto) { _, newItem in
                    guard let newItem else { return }
                    isProcessingPhoto = true
                    viewModel.avatarUploadError = nil
                    
                    Task {
                        do {
                            if let data = try await newItem.loadTransferable(type: Data.self),
                               let image = UIImage(data: data) {
                                await MainActor.run {
                                    viewModel.profileImage = image
                                }
                            } else {
                                await MainActor.run {
                                    viewModel.avatarUploadError = "Unable to load the selected image. Please try another file."
                                }
                            }
                        } catch {
                            await MainActor.run {
                                viewModel.avatarUploadError = "Could not access the selected photo."
                            }
                        }
                        
                        await MainActor.run {
                            isProcessingPhoto = false
                        }
                    }
                }
            }
            .padding(.horizontal, 24)
            
            if viewModel.isUploadingAvatar {
                ProgressView("Uploading avatar...")
                    .tint(.primaryPurple)
                    .foregroundColor(.white)
            }
            
            if let avatarError = viewModel.avatarUploadError {
                Text(avatarError)
                    .font(.caption)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            } else if viewModel.profileImage == nil {
                Text("You can keep the default illustration or upload your own photo later.")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            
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

#Preview {
    ImprovedOnboardingView()
        .environmentObject(AppViewModel())
}
