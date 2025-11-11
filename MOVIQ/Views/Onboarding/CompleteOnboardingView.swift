//
//  CompleteOnboardingView.swift
//  MOVIQ

import SwiftUI
import AVKit

struct CompleteOnboardingView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appViewModel: AppViewModel
    
    // Store data locally in this view to prevent loss
    @State private var currentStep: Int = 0
    @State private var dateOfBirth = Calendar.current.date(byAdding: .year, value: -18, to: Date()) ?? Date()
    @State private var gender: String = "boy"
    @State private var bio: String = ""
    @State private var country: String = ""
    @State private var selectedLanguages: Set<String> = ["English"]
    @State private var selectedGenres: Set<MovieGenre> = []
    @State private var watchFrequency: String = "Weekly"
    
    @State private var isSaving = false
    @State private var showError = false
    @State private var errorMessage: String = ""
    @State private var showSuccess = false
    
    let username: String
    
    init(username: String = "") {
        self.username = username
    }
    
    var body: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            Color.black.opacity(0.5)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                ProgressView(value: Double(currentStep + 1) / 4.0, total: 1.0)
                    .progressViewStyle(LinearProgressViewStyle(tint: .primaryPurple))
                    .padding(.horizontal, 40)
                    .padding(.top, 60)
                
                Text("Step \(currentStep + 1) of 4")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
                    .padding(.top, 8)
                
                Spacer()
                
                // Step content with state preservation
                Group {
                    if currentStep == 0 {
                        step1PersonalInfo()
                    } else if currentStep == 1 {
                        step2FavoriteGenres()
                    } else if currentStep == 2 {
                        step3LanguagesAndCountry()
                    } else if currentStep == 3 {
                        step4WatchFrequencyAndSummary()
                    }
                }
                
                Spacer()
                
                HStack(spacing: 16) {
                    if currentStep > 0 {
                        Button(action: {
                            withAnimation {
                                currentStep -= 1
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
                    
                    Button(action: {
                        if currentStep < 3 {
                            withAnimation {
                                currentStep += 1
                            }
                        } else {
                            Task {
                                await saveAllData()
                            }
                        }
                    }) {
                        if isSaving {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                        } else {
                            HStack {
                                Text(currentStep == 3 ? "Complete" : "Next")
                                Image(systemName: currentStep == 3 ? "checkmark" : "arrow.right")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                        }
                    }
                    .padding(.horizontal, 24)
                    .background(Color.primaryPurple)
                    .cornerRadius(25)
                    .opacity(isValidStep() ? 1.0 : 0.5)
                    .disabled(!isValidStep() || isSaving)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
        .alert("Error", isPresented: $showError) {
            Button("OK") { }
        } message: {
            Text(errorMessage)
        }
        .alert("Success", isPresented: $showSuccess) {
            Button("Continue") {
                dismiss()
            }
        } message: {
            Text("Your profile has been completed successfully!")
        }
    }
    
    @ViewBuilder
    private func step1PersonalInfo() -> some View {
        VStack(spacing: 24) {
            VStack(spacing: 8) {
                Text("Let's Start!")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Tell us about yourself")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            ScrollView {
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Date of Birth", systemImage: "calendar")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        DatePicker(
                            "Select date",
                            selection: $dateOfBirth,
                            displayedComponents: .date
                        )
                        .datePickerStyle(.graphical)
                        .tint(.primaryPurple)
                        .frame(height: 300)
                    }
                    .padding(16)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(12)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Gender", systemImage: "person.fill")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        HStack(spacing: 12) {
                            ForEach(["boy", "girl", "other"], id: \.self) { g in
                                Button(action: { gender = g }) {
                                    Text(g.capitalized)
                                        .font(.subheadline)
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(gender == g ? Color.primaryPurple : Color.white.opacity(0.2))
                                        .cornerRadius(8)
                                }
                            }
                        }
                    }
                    .padding(16)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(12)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Bio (Optional)", systemImage: "text.quote")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        TextEditor(text: $bio)
                            .scrollContentBackground(.hidden)
                            .foregroundColor(.white)
                            .frame(height: 100)
                            .padding(12)
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(8)
                    }
                    .padding(16)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(12)
                }
                .padding(.horizontal, 24)
            }
        }
        .padding(.horizontal, 24)
    }
    
    @ViewBuilder
    private func step2FavoriteGenres() -> some View {
        VStack(spacing: 24) {
            VStack(spacing: 8) {
                Text("Favorite Genres")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Select your favorite movie genres")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            ScrollView {
                VStack(spacing: 12) {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(MovieGenre.allCases, id: \.self) { genre in
                            Button(action: {
                                if selectedGenres.contains(genre) {
                                    selectedGenres.remove(genre)
                                } else {
                                    selectedGenres.insert(genre)
                                }
                                print("✅ Genre toggled: \(genre.rawValue), Total: \(selectedGenres.count)")
                            }) {
                                VStack(spacing: 8) {
                                    Image(systemName: genre.icon)
                                        .font(.system(size: 20))
                                    
                                    Text(genre.rawValue)
                                        .font(.caption)
                                        .lineLimit(1)
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 100)
                                .foregroundColor(.white)
                                .background(selectedGenres.contains(genre) ? Color.primaryPurple : Color.white.opacity(0.1))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(
                                            selectedGenres.contains(genre) ? Color.primaryPurple : Color.clear,
                                            lineWidth: 2
                                        )
                                )
                            }
                        }
                    }
                    
                    Text("\(selectedGenres.count) selected")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                .padding(.horizontal, 24)
            }
        }
        .padding(.horizontal, 24)
    }
    
    @ViewBuilder
    private func step3LanguagesAndCountry() -> some View {
        VStack(spacing: 24) {
            VStack(spacing: 8) {
                Text("Languages & Location")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Select your languages and country")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            ScrollView {
                VStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Preferred Languages", systemImage: "globe")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        VStack(spacing: 8) {
                            ForEach(["English", "French", "Arabic", "Spanish", "German"], id: \.self) { language in
                                Button(action: {
                                    if selectedLanguages.contains(language) {
                                        selectedLanguages.remove(language)
                                    } else {
                                        selectedLanguages.insert(language)
                                    }
                                    print("✅ Language toggled: \(language), Total: \(selectedLanguages.count)")
                                }) {
                                    HStack {
                                        Image(systemName: selectedLanguages.contains(language) ? "checkmark.circle.fill" : "circle")
                                            .foregroundColor(.primaryPurple)
                                        
                                        Text(language)
                                            .foregroundColor(.white)
                                        
                                        Spacer()
                                    }
                                    .padding(.vertical, 12)
                                    .padding(.horizontal, 16)
                                    .background(Color.white.opacity(0.1))
                                    .cornerRadius(8)
                                }
                            }
                        }
                    }
                    .padding(16)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(12)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Country", systemImage: "flag")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Menu {
                            ForEach(countries, id: \.self) { countryName in
                                Button(action: { country = countryName }) {
                                    HStack {
                                        Text(countryName)
                                        if country == countryName {
                                            Image(systemName: "checkmark")
                                        }
                                    }
                                }
                            }
                        } label: {
                            HStack {
                                Text(country.isEmpty ? "Select a country" : country)
                                    .foregroundColor(country.isEmpty ? .white.opacity(0.6) : .white)
                                
                                Spacer()
                                
                                Image(systemName: "chevron.down")
                                    .foregroundColor(.primaryPurple)
                            }
                            .padding(12)
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(8)
                        }
                    }
                    .padding(16)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(12)
                }
                .padding(.horizontal, 24)
            }
        }
        .padding(.horizontal, 24)
    }
    
    @ViewBuilder
    private func step4WatchFrequencyAndSummary() -> some View {
        VStack(spacing: 24) {
            VStack(spacing: 8) {
                Text("Almost Done!")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                
                Text("How often do you watch movies?")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 12) {
                        ForEach(["Daily", "Few times a week", "Weekly", "Few times a month", "Monthly", "Rarely"], id: \.self) { frequency in
                            Button(action: {
                                watchFrequency = frequency
                                print("✅ Frequency selected: \(frequency)")
                            }) {
                                HStack {
                                    Text(frequency)
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    
                                    Spacer()
                                    
                                    Image(systemName: watchFrequency == frequency ? "checkmark.circle.fill" : "circle")
                                        .foregroundColor(.primaryPurple)
                                }
                                .padding(.vertical, 16)
                                .padding(.horizontal, 16)
                                .background(watchFrequency == frequency ? Color.primaryPurple.opacity(0.2) : Color.white.opacity(0.1))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(
                                            watchFrequency == frequency ? Color.primaryPurple : Color.clear,
                                            lineWidth: 2
                                        )
                                )
                            }
                        }
                    }
                    
                    Divider()
                        .background(Color.white.opacity(0.3))
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Your Profile Summary")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        SummaryRow(label: "Genres", value: selectedGenres.map { $0.rawValue }.joined(separator: ", "))
                        SummaryRow(label: "Languages", value: selectedLanguages.joined(separator: ", "))
                        SummaryRow(label: "Watch Frequency", value: watchFrequency)
                    }
                    .padding(16)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(12)
                }
                .padding(.horizontal, 24)
            }
        }
        .padding(.horizontal, 24)
    }
    
    private func isValidStep() -> Bool {
        let isValid: Bool
        switch currentStep {
        case 0:
            isValid = age >= 13 && !gender.isEmpty
        case 1:
            isValid = !selectedGenres.isEmpty
        case 2:
            isValid = !selectedLanguages.isEmpty
        case 3:
            isValid = !watchFrequency.isEmpty && !selectedGenres.isEmpty && !selectedLanguages.isEmpty
        default:
            isValid = false
        }
        
        print("🔎 isValidStep(\(currentStep)): \(isValid)")
        return isValid
    }
    
    private var age: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year], from: dateOfBirth, to: Date())
        return components.year ?? 0
    }
    
    private func saveAllData() async {
        isSaving = true
        
        // Verify all data is selected
        print("🔍 VALIDATION CHECK:")
        print("   - selectedGenres count: \(selectedGenres.count)")
        print("   - selectedLanguages: \(selectedLanguages)")
        print("   - watchFrequency: '\(watchFrequency)'")
        
        if selectedGenres.isEmpty {
            errorMessage = "❌ Please select at least one genre!"
            showError = true
            isSaving = false
            print("❌ ERROR: No genres selected!")
            return
        }
        
        if selectedLanguages.isEmpty {
            errorMessage = "❌ Please select at least one language!"
            showError = true
            isSaving = false
            print("❌ ERROR: No languages selected!")
            return
        }
        
        if watchFrequency.isEmpty {
            errorMessage = "❌ Please select watch frequency!"
            showError = true
            isSaving = false
            print("❌ ERROR: No watch frequency selected!")
            return
        }
        
        let dateFormatter = ISO8601DateFormatter()
        let dateString = dateFormatter.string(from: dateOfBirth)
        let genderValue = gender.lowercased() == "girl" ? "girl" : "boy"
        
        print("🎯 FINAL DATA TO SEND:")
        print("   - genres: \(selectedGenres.map { $0.rawValue })")
        print("   - languages: \(Array(selectedLanguages))")
        print("   - watchFrequency: \(watchFrequency)")
        
        let completeProfile = CompleteUserProfile(
            dateOfBirth: dateString,
            gender: genderValue,
            bio: bio.isEmpty ? nil : bio,
            country: country.isEmpty ? nil : country,
            preferredLanguages: Array(selectedLanguages),
            favoriteGenres: selectedGenres.map { $0.rawValue },
            watchFrequency: watchFrequency
        )
        
        do {
            try await AuthService.shared.updateCompleteUserProfile(completeProfile)
            showSuccess = true
            
            // Reload user profile to update hasCompletedSetup in appViewModel
            try await appViewModel.refreshUserProfile()
            
            // Dismiss after a short delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                dismiss()
            }
        } catch {
            errorMessage = "Failed to save profile: \(error.localizedDescription)"
            showError = true
            print("❌ Error saving: \(error)")
        }
        
        isSaving = false
    }
    
    private var countries: [String] {
        [
            "Afghanistan", "Albania", "Algeria", "Andorra", "Angola",
            "Argentina", "Armenia", "Australia", "Austria", "Azerbaijan",
            "Bahamas", "Bahrain", "Bangladesh", "Barbados", "Belarus",
            "Belgium", "Belize", "Benin", "Bhutan", "Bolivia",
            "Bosnia and Herzegovina", "Botswana", "Brazil", "Brunei", "Bulgaria",
            "Burkina Faso", "Burundi", "Cambodia", "Cameroon", "Canada",
            "Cape Verde", "Central African Republic", "Chad", "Chile", "China",
            "Colombia", "Comoros", "Congo", "Costa Rica", "Croatia",
            "Cuba", "Cyprus", "Czechia", "Denmark", "Djibouti",
            "Dominica", "Dominican Republic", "Ecuador", "Egypt", "El Salvador",
            "Equatorial Guinea", "Eritrea", "Estonia", "Eswatini", "Ethiopia",
            "Fiji", "Finland", "France", "Gabon", "Gambia",
            "Georgia", "Germany", "Ghana", "Greece", "Grenada",
            "Guatemala", "Guinea", "Guinea-Bissau", "Guyana", "Haiti",
            "Honduras", "Hungary", "Iceland", "India", "Indonesia",
            "Iran", "Iraq", "Ireland", "Israel", "Italy",
            "Jamaica", "Japan", "Jordan", "Kazakhstan", "Kenya",
            "Kiribati", "Korea (North)", "Korea (South)", "Kosovo", "Kuwait",
            "Kyrgyzstan", "Laos", "Latvia", "Lebanon", "Lesotho",
            "Liberia", "Libya", "Liechtenstein", "Lithuania", "Luxembourg",
            "Madagascar", "Malawi", "Malaysia", "Maldives", "Mali",
            "Malta", "Marshall Islands", "Mauritania", "Mauritius", "Mexico",
            "Micronesia", "Moldova", "Monaco", "Mongolia", "Montenegro",
            "Morocco", "Mozambique", "Myanmar", "Namibia", "Nauru",
            "Nepal", "Netherlands", "New Zealand", "Nicaragua", "Niger",
            "Nigeria", "North Macedonia", "Norway", "Oman", "Pakistan",
            "Palau", "Palestine", "Panama", "Papua New Guinea", "Paraguay",
            "Peru", "Philippines", "Poland", "Portugal", "Qatar",
            "Romania", "Russia", "Rwanda", "Saint Kitts and Nevis", "Saint Lucia",
            "Saint Vincent and the Grenadines", "Samoa", "San Marino", "Sao Tome and Principe", "Saudi Arabia",
            "Senegal", "Serbia", "Seychelles", "Sierra Leone", "Singapore",
            "Slovakia", "Slovenia", "Solomon Islands", "Somalia", "South Africa",
            "South Sudan", "Spain", "Sri Lanka", "Sudan", "Suriname",
            "Sweden", "Switzerland", "Syria", "Taiwan", "Tajikistan",
            "Tanzania", "Thailand", "Timor-Leste", "Togo", "Tonga",
            "Trinidad and Tobago", "Tunisia", "Turkey", "Turkmenistan", "Tuvalu",
            "Uganda", "Ukraine", "United Arab Emirates", "United Kingdom", "United States",
            "Uruguay", "Uzbekistan", "Vanuatu", "Vatican City", "Venezuela",
            "Vietnam", "Yemen", "Zambia", "Zimbabwe"
        ]
    }
}

struct SummaryRow: View {
    let label: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundColor(.white.opacity(0.6))
            
            Text(value)
                .font(.subheadline)
                .foregroundColor(.white)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 8)
    }
}

#Preview {
    CompleteOnboardingView(username: "testuser")
}
