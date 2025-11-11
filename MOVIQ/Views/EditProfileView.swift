import SwiftUI
import AVKit
import UIKit

struct EditProfileView: View {
    @EnvironmentObject var appViewModel: AppViewModel
    @Environment(\.dismiss) var dismiss
    @State private var username: String = ""
    @State private var email: String = ""
    @State private var bio: String = ""
    @State private var selectedGender: String = "boy"
    @State private var selectedDate = Date()
    @State private var selectedCountry: String = "Niger"
    @State private var isSaving = false
    @State private var showSuccess = false
    @State private var errorMessage: String?
    @State private var isAnimating = false

    // Valeurs fallback
    @State private var defaultAvatarBoy = "https://avatar.iran.liara.run/public/boy"
    @State private var defaultAvatarGirl = "https://avatar.iran.liara.run/public/girl"

    // Liste des pays
    let countries = [
        "Afghanistan", "Albania", "Algeria", "Andorra", "Angola", "Argentina", "Armenia", "Australia",
        "Austria", "Azerbaijan", "Bahamas", "Bahrain", "Bangladesh", "Barbados", "Belarus", "Belgium",
        "Belize", "Benin", "Bhutan", "Bolivia", "Bosnia and Herzegovina", "Botswana", "Brazil", "Brunei",
        "Bulgaria", "Burkina Faso", "Burundi", "Cambodia", "Cameroon", "Canada", "Cape Verde", "Central African Republic",
        "Chad", "Chile", "China", "Colombia", "Comoros", "Congo", "Costa Rica", "Croatia", "Cuba", "Cyprus",
        "Czech Republic", "Denmark", "Djibouti", "Dominica", "Dominican Republic", "East Timor", "Ecuador", "Egypt",
        "El Salvador", "Equatorial Guinea", "Eritrea", "Estonia", "Ethiopia", "Fiji", "Finland", "France",
        "Gabon", "Gambia", "Georgia", "Germany", "Ghana", "Greece", "Grenada", "Guatemala", "Guinea", "Guinea-Bissau",
        "Guyana", "Haiti", "Honduras", "Hong Kong", "Hungary", "Iceland", "India", "Indonesia", "Iran", "Iraq",
        "Ireland", "Israel", "Italy", "Ivory Coast", "Jamaica", "Japan", "Jordan", "Kazakhstan", "Kenya", "Kiribati",
        "Kuwait", "Kyrgyzstan", "Laos", "Latvia", "Lebanon", "Lesotho", "Liberia", "Libya", "Liechtenstein", "Lithuania",
        "Luxembourg", "Macao", "Madagascar", "Malawi", "Malaysia", "Maldives", "Mali", "Malta", "Marshall Islands", "Mauritania",
        "Mauritius", "Mexico", "Micronesia", "Moldova", "Monaco", "Mongolia", "Montenegro", "Morocco", "Mozambique", "Myanmar",
        "Namibia", "Nauru", "Nepal", "Netherlands", "New Zealand", "Nicaragua", "Niger", "Nigeria", "North Korea", "North Macedonia",
        "Norway", "Oman", "Pakistan", "Palau", "Palestine", "Panama", "Papua New Guinea", "Paraguay", "Peru", "Philippines",
        "Poland", "Portugal", "Qatar", "Romania", "Russia", "Rwanda", "Saint Kitts and Nevis", "Saint Lucia", "Saint Vincent and the Grenadines",
        "Samoa", "San Marino", "Sao Tome and Principe", "Saudi Arabia", "Senegal", "Serbia", "Seychelles", "Sierra Leone", "Singapore",
        "Slovakia", "Slovenia", "Solomon Islands", "Somalia", "South Africa", "South Korea", "South Sudan", "Spain", "Sri Lanka",
        "Sudan", "Suriname", "Sweden", "Switzerland", "Syria", "Taiwan", "Tajikistan", "Tanzania", "Thailand", "Togo",
        "Tonga", "Trinidad and Tobago", "Tunisia", "Turkey", "Turkmenistan", "Tuvalu", "Uganda", "Ukraine", "United Arab Emirates",
        "United Kingdom", "United States", "Uruguay", "Uzbekistan", "Vanuatu", "Vatican City", "Venezuela", "Vietnam", "Yemen",
        "Zambia", "Zimbabwe"
    ]

    // Runtime-safe female icon (use figure.dress when available, else fallback)
    private var femaleIconName: String {
        if UIImage(systemName: "figure.dress") != nil {
            return "figure.dress"
        }
        return "person.fill"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // 🎬 Fond vidéo MOVIQ
                VideoBackgroundView(videoName: "background_video")
                    .ignoresSafeArea()

                // 🌫️ Voile lisibilité premium
                LinearGradient(
                    colors: [
                        Color.black.opacity(0.55),
                        Color.primaryPurple.opacity(0.35),
                        Color.black.opacity(0.50)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 28) {
                        // 🎯 Header avec close button
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Edit Profile")
                                    .font(.system(size: 28, weight: .bold, design: .default))
                                    .foregroundColor(.white)
                                Text("Update your information")
                                    .font(.system(size: 13, weight: .semibold, design: .default))
                                    .foregroundColor(.white.opacity(0.7))
                                    .tracking(0.5)
                            }
                            Spacer()
                            Button(action: { dismiss() }) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 24, weight: .semibold))
                                    .foregroundColor(.white.opacity(0.6))
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 20)

                        // 👤 Avatar Preview
                        VStack(spacing: 16) {
                            let avatarURL: URL? = {
                                let gender = selectedGender
                                let username = username.isEmpty ? appViewModel.userProfile?.username ?? "user" : username
                                let base = gender == "girl" ? defaultAvatarGirl : defaultAvatarBoy
                                return URL(string: "\(base)?username=\(username)")
                            }()

                            ZStack {
                                Circle()
                                    .stroke(
                                        AngularGradient(
                                            colors: [.purple, .pink, .cyan, .pink, .purple],
                                            center: .center
                                        ),
                                        lineWidth: 6
                                    )
                                    .frame(width: 160, height: 160)
                                    .shadow(color: .purple.opacity(0.8), radius: 20)

                                AsyncImage(url: avatarURL) { phase in
                                    if let image = phase.image {
                                        image
                                            .resizable()
                                            .scaledToFill()
                                    } else {
                                        Image(systemName: "person.fill")
                                            .resizable()
                                            .scaledToFit()
                                            .padding(30)
                                            .foregroundColor(.white.opacity(0.5))
                                    }
                                }
                                .frame(width: 150, height: 150)
                                .clipShape(Circle())
                            }

                            Text("Avatar Preview")
                                .font(.system(size: 13, weight: .semibold, design: .default))
                                .foregroundColor(.white.opacity(0.7))
                                .tracking(0.4)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)

                        // 📝 Form Fields
                        VStack(spacing: 16) {
                            // Username
                            EditableFieldView(
                                icon: "person.fill",
                                label: "Username",
                                placeholder: appViewModel.userProfile?.username ?? "",
                                text: $username
                            )

                            // Email
                            EditableFieldView(
                                icon: "envelope.fill",
                                label: "Email",
                                placeholder: appViewModel.userProfile?.email ?? "",
                                text: $email
                            )

                            // Bio
                            VStack(alignment: .leading, spacing: 10) {
                                HStack(spacing: 8) {
                                    Image(systemName: "quote.bubble.fill")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.primaryPurple)
                                    Text("Bio")
                                        .font(.system(size: 13, weight: .semibold, design: .default))
                                        .foregroundColor(.white.opacity(0.8))
                                    Spacer()
                                }
                                .padding(.horizontal, 4)

                                TextEditor(text: $bio)
                                    .frame(height: 90)
                                    .scrollContentBackground(.hidden)
                                    .font(.system(size: 15, weight: .medium, design: .default))
                                    .foregroundColor(.white)
                                    .padding(12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 16)
                                            .fill(Color.white.opacity(0.06))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 16)
                                                    .stroke(
                                                        LinearGradient(
                                                            colors: [.purple.opacity(0.3), .pink.opacity(0.1)],
                                                            startPoint: .topLeading,
                                                            endPoint: .bottomTrailing
                                                        ),
                                                        lineWidth: 1
                                                    )
                                            )
                                    )
                            }

                            // Gender Selection
                            VStack(alignment: .leading, spacing: 10) {
                                HStack(spacing: 8) {
                                    Image(systemName: "figure.and.child.holdinghands")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.primaryPurple)
                                    Text("Gender")
                                        .font(.system(size: 13, weight: .semibold, design: .default))
                                        .foregroundColor(.white.opacity(0.8))
                                    Spacer()
                                }
                                .padding(.horizontal, 4)

                                HStack(spacing: 12) {
                                    GenderButtonView(
                                        title: "Male",
                                        icon: "figure.stand",
                                        isSelected: selectedGender == "boy",
                                        action: { selectedGender = "boy" }
                                    )

                                    GenderButtonView(
                                        title: "Female",
                                        icon: femaleIconName,
                                        isSelected: selectedGender == "girl",
                                        action: { selectedGender = "girl" }
                                    )
                                }
                            }

                            // Date of Birth
                            VStack(alignment: .leading, spacing: 10) {
                                HStack(spacing: 8) {
                                    Image(systemName: "calendar")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.primaryPurple)
                                    Text("Birth Date")
                                        .font(.system(size: 13, weight: .semibold, design: .default))
                                        .foregroundColor(.white.opacity(0.8))
                                    Spacer()
                                }
                                .padding(.horizontal, 4)

                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(Color.white.opacity(0.06))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 14)
                                                .stroke(
                                                    LinearGradient(
                                                        colors: [.purple.opacity(0.2), .pink.opacity(0.1)],
                                                        startPoint: .topLeading,
                                                        endPoint: .bottomTrailing
                                                    ),
                                                    lineWidth: 1
                                                )
                                        )
                                    
                                    DatePicker(
                                        "",
                                        selection: $selectedDate,
                                        displayedComponents: [.date]
                                    )
                                    .datePickerStyle(.compact)
                                    .environment(\.locale, Locale(identifier: "en_US"))
                                    .tint(.white)
                                    .labelsHidden()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 12)
                                }
                                .frame(height: 50)
                            }

                            // Country
                            VStack(alignment: .leading, spacing: 10) {
                                HStack(spacing: 8) {
                                    Image(systemName: "flag.fill")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.primaryPurple)
                                    Text("Country")
                                        .font(.system(size: 13, weight: .semibold, design: .default))
                                        .foregroundColor(.white.opacity(0.8))
                                    Spacer()
                                }
                                .padding(.horizontal, 4)

                                Menu {
                                    Picker("Country", selection: $selectedCountry) {
                                        ForEach(countries, id: \.self) { country in
                                            Text(country).tag(country)
                                        }
                                    }
                                } label: {
                                    HStack {
                                        Text(selectedCountry)
                                            .font(.system(size: 15, weight: .semibold, design: .default))
                                            .foregroundColor(.white)
                                        Spacer()
                                        Image(systemName: "chevron.down")
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundColor(.white.opacity(0.6))
                                    }
                                    .padding(12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 14)
                                            .fill(Color.white.opacity(0.06))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 14)
                                                    .stroke(
                                                        LinearGradient(
                                                            colors: [.purple.opacity(0.2), .pink.opacity(0.1)],
                                                            startPoint: .topLeading,
                                                            endPoint: .bottomTrailing
                                                        ),
                                                        lineWidth: 1
                                                    )
                                            )
                                    )
                                }
                            }
                        }
                        .padding(.horizontal)

                        // 💾 Save Button
                        Button(action: saveProfile) {
                            HStack(spacing: 12) {
                                if isSaving {
                                    ProgressView()
                                        .tint(.white)
                                } else {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 18, weight: .semibold))
                                    Text("Save Changes")
                                        .font(.system(size: 16, weight: .bold, design: .default))
                                }
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(
                                    colors: [.primaryPurple.opacity(0.9), .pink.opacity(0.7)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .cornerRadius(18)
                            .shadow(color: .purple.opacity(0.5), radius: 12, x: 0, y: 6)
                        }
                        .disabled(isSaving)
                        .padding(.horizontal)

                        if let error = errorMessage {
                            HStack(spacing: 10) {
                                Image(systemName: "exclamationmark.circle.fill")
                                    .foregroundColor(.red)
                                Text(error)
                                    .font(.system(size: 13, weight: .semibold, design: .default))
                                    .foregroundColor(.red)
                                Spacer()
                            }
                            .padding(12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.red.opacity(0.15))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.red.opacity(0.3), lineWidth: 1)
                                    )
                            )
                            .padding(.horizontal)
                        }

                        Spacer().frame(height: 20)
                    }
                }
            }
        }
        .onAppear {
            username = appViewModel.userProfile?.username ?? ""
            email = appViewModel.userProfile?.email ?? ""
            bio = appViewModel.userProfile?.bio ?? ""
            selectedGender = appViewModel.userProfile?.gender ?? "boy"
            selectedCountry = appViewModel.userProfile?.country ?? "Niger"
            
            // Parse la date si elle existe
            if let dobString = appViewModel.userProfile?.dateOfBirth {
                let formatter = DateFormatter()
                formatter.dateFormat = "yyyy-MM-dd"
                if let date = formatter.date(from: String(dobString.prefix(10))) {
                    selectedDate = date
                }
            }
        }
    }

    private func saveProfile() {
        isSaving = true
        errorMessage = nil

        // Formater la date en string "yyyy-MM-dd"
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let dobString = formatter.string(from: selectedDate)

        // Préparer les données à envoyer
        var updateData: [String: Any] = [
            "username": username,
            "email": email,
            "bio": bio,
            "gender": selectedGender,
            "dateOfBirth": dobString,
            "country": selectedCountry
        ]

        // Appeler l'API pour sauvegarder
        Task {
            do {
                let success = try await APIService.shared.updateProfile(with: updateData)
                
                if success {
                    DispatchQueue.main.async {
                        isSaving = false
                        showSuccess = true
                        
                        // Mettre à jour le userProfile dans appViewModel
                        if var profile = appViewModel.userProfile {
                            profile.username = username
                            profile.email = email
                            profile.bio = bio
                            profile.gender = selectedGender
                            profile.dateOfBirth = dobString
                            profile.country = selectedCountry
                            appViewModel.userProfile = profile
                        }
                        
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            dismiss()
                        }
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    isSaving = false
                    errorMessage = "Erreur lors de la sauvegarde: \(error.localizedDescription)"
                }
            }
        }
    }
}

// MARK: - Editable Field Component
struct EditableFieldView: View {
    let icon: String
    let label: String
    let placeholder: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primaryPurple)
                Text(label)
                    .font(.system(size: 13, weight: .semibold, design: .default))
                    .foregroundColor(.white.opacity(0.8))
                Spacer()
            }
            .padding(.horizontal, 4)

            TextField("", text: $text)
                .placeholder(when: text.isEmpty) {
                    Text(placeholder)
                        .foregroundColor(.white.opacity(0.5))
                }
                .font(.system(size: 15, weight: .semibold, design: .default))
                .foregroundColor(.white)
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.white.opacity(0.06))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(
                                    LinearGradient(
                                        colors: [.purple.opacity(0.2), .pink.opacity(0.1)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1
                                )
                        )
                )
        }
    }
}

// MARK: - Gender Button Component
struct GenderButtonView: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    @State private var isPressed = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                // Render a themed gradient inside the SF Symbol when selected,
                // otherwise show a subtle white icon
                if isSelected {
                    LinearGradient(
                        colors: [.pink, .primaryPurple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .mask(
                        Image(systemName: icon)
                            .font(.system(size: 28, weight: .bold))
                            .frame(height: 32)
                    )
                } else {
                    Image(systemName: icon)
                        .font(.system(size: 28, weight: .bold))
                        .frame(height: 32)
                        .foregroundColor(.white.opacity(0.78))
                }
                Text(title)
                    .font(.system(size: 14, weight: .semibold, design: .default))
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        isSelected ?
                        LinearGradient(
                            colors: [.primaryPurple.opacity(0.8), .pink.opacity(0.6)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ) : LinearGradient(
                            colors: [.white.opacity(0.08), .white.opacity(0.04)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                LinearGradient(
                                    colors: isSelected ?
                                    [.purple.opacity(0.5), .pink.opacity(0.3)] :
                                    [.white.opacity(0.15), .white.opacity(0.05)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )
            )
            .scaleEffect(isPressed ? 0.95 : 1.0)
        }
        .onLongPressGesture(minimumDuration: 0.05, perform: {}, onPressingChanged: { pressed in
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = pressed
            }
        })
    }
}

// MARK: - Placeholder Extension
extension View {
    func placeholder<Content: View>(when shouldShow: Bool, alignment: Alignment = .leading, @ViewBuilder placeholder: () -> Content) -> some View {
        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}

#Preview {
    EditProfileView()
        .environmentObject(AppViewModel())
}
