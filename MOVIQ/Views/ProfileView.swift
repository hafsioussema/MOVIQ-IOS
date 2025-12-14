import SwiftUI
import AVKit

struct ProfileView: View {
    @EnvironmentObject var appViewModel: AppViewModel
    @State private var isLoggingOut = false
    @State private var animateAvatar = false
    @State private var animateParticles = false
    @State private var showEditOptions = false

    // Valeurs fallback
    @State private var defaultAvatarBoy = "https://avatar.iran.liara.run/public/boy"
    @State private var defaultAvatarGirl = "https://avatar.iran.liara.run/public/girl"
    
    @StateObject private var gamificationViewModel = GamificationViewModel()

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
                
                // ✨ Particules décoratives animées
                Canvas { context, size in
                    for i in 0..<20 {
                        var path = Path()
                        let x = Double(i % 5) * 100
                        let y = Double(i / 5) * 150
                        let scale = animateParticles ? 1.2 : 0.8
                        path.addEllipse(in: CGRect(x: x, y: y, width: 3 * scale, height: 3 * scale))
                        context.fill(path, with: .color(.purple.opacity(Double.random(in: 0.15...0.35))))
                    }
                }
                .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 32) {
                        // 👤 Avatar Section - Premium (EN PREMIER)
                        VStack(spacing: 20) {
                            let avatarURL: URL? = {
                                if let avatar = appViewModel.userProfile?.avatar {
                                    return URL(string: APIService.shared.baseURL + "/uploads/" + avatar)
                                } else {
                                    let gender = appViewModel.userProfile?.gender ?? "boy"
                                    let username = appViewModel.userProfile?.username ?? "user"
                                    let base = gender == "girl" ? defaultAvatarGirl : defaultAvatarBoy
                                    return URL(string: "\(base)?username=\(username)")
                                }
                            }()

                            ZStack {
                                // Halo extérieur animé triple-couche
                                Circle()
                                    .stroke(
                                        LinearGradient(
                                            colors: [.purple.opacity(0.3), .pink.opacity(0.15), .purple.opacity(0.2)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 10
                                    )
                                    .frame(width: 210, height: 210)
                                    .blur(radius: 3)
                                    .scaleEffect(animateAvatar ? 1.08 : 0.95)

                                // Halo principal AngularGradient
                                Circle()
                                    .stroke(
                                        AngularGradient(
                                            colors: [.purple, .pink, .cyan, .pink, .purple],
                                            center: .center
                                        ),
                                        lineWidth: 7
                                    )
                                    .frame(width: 185, height: 185)
                                    .shadow(color: .purple.opacity(0.9), radius: 25, x: 0, y: 0)
                                    .shadow(color: .pink.opacity(0.7), radius: 12, x: 0, y: 0)
                                    .shadow(color: .cyan.opacity(0.4), radius: 8, x: 0, y: 0)
                                
                                // Halo blanc intérieur brillant
                                Circle()
                                    .stroke(
                                        LinearGradient(
                                            colors: [.white.opacity(0.4), .clear, .white.opacity(0.2)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 2.5
                                    )
                                    .frame(width: 180, height: 180)
                                    .opacity(animateAvatar ? 0.9 : 0.4)

                                // Edit button overlay
                                NavigationLink(destination: EditProfileView()) {
                                    Image(systemName: "pencil.circle.fill")
                                        .font(.system(size: 32, weight: .semibold))
                                        .foregroundColor(.primaryPurple)
                                        .background(
                                            Circle()
                                                .fill(Color.black.opacity(0.5))
                                                .frame(width: 48, height: 48)
                                        )
                                }
                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                                .offset(x: -12, y: 12)

                                AsyncImage(url: avatarURL) { phase in
                                    if let image = phase.image {
                                        image
                                            .resizable()
                                            .scaledToFill()
                                    } else if phase.error != nil {
                                        Image(systemName: "person.fill")
                                            .resizable()
                                            .scaledToFit()
                                            .padding(40)
                                            .foregroundColor(.white.opacity(0.6))
                                    } else {
                                        ZStack {
                                            Circle()
                                                .fill(Color.primaryPurple.opacity(0.2))
                                            ProgressView()
                                                .tint(.white)
                                        }
                                    }
                                }
                                .frame(width: 165, height: 165)
                                .clipShape(Circle())
                                .overlay(
                                    Circle()
                                        .stroke(
                                            LinearGradient(
                                                colors: [.white.opacity(0.5), .clear],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ),
                                            lineWidth: 2
                                        )
                                        .frame(width: 165, height: 165)
                                )
                            }
                            .padding(.top, 40)
                            .onAppear {
                                withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                                    animateAvatar = true
                                }
                                withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
                                    animateParticles = true
                                }
                                
                                // Load Gamification Data
                                if gamificationViewModel.profile == nil {
                                    gamificationViewModel.loadData()
                                }
                            }

                            VStack(spacing: 10) {
                                Text(appViewModel.userProfile?.username ?? "User")
                                    .font(.system(size: 32, weight: .bold, design: .default))
                                    .foregroundColor(.white)
                                    .shadow(color: .purple.opacity(0.6), radius: 5, x: 0, y: 2)

                                Text(appViewModel.userProfile?.email ?? "")
                                    .font(.system(size: 15, weight: .semibold, design: .default))
                                    .foregroundColor(.white.opacity(0.8))
                                    .tracking(0.8)
                                    .lineLimit(1)
                                
                                // 🏅 Equipped Badge
                                if let badge = gamificationViewModel.profile?.equippedBadge {
                                    HStack(spacing: 6) {
                                        if badge.iconUrl.count <= 2 {
                                            Text(badge.iconUrl)
                                                .font(.system(size: 20))
                                        } else {
                                            AsyncImage(url: URL(string: badge.iconUrl)) { image in
                                                image.resizable()
                                                    .interpolation(.high)
                                            } placeholder: {
                                                Circle().fill(Color.white.opacity(0.2))
                                            }
                                            .frame(width: 24, height: 24)
                                            .clipShape(Circle())
                                        }
                                        
                                        Text(badge.name)
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(Color.white.opacity(0.1))
                                            .cornerRadius(8)
                                    }
                                    .padding(.top, 4)
                                }
                            }
                        }

                        // 💬 Bio avec design premium
                        if let bio = appViewModel.userProfile?.bio, !bio.isEmpty {
                            VStack(spacing: 12) {
                                HStack(spacing: 8) {
                                    Image(systemName: "quote.bubble.fill")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.primaryPurple)
                                    Text("Bio")
                                        .font(.subheadline.bold())
                                        .foregroundColor(.white)
                                    Spacer()
                                }
                                .padding(.horizontal)
                                
                                Text("\"\(bio)\"")
                                    .font(.system(size: 15, weight: .medium, design: .default).italic())
                                    .foregroundColor(.white.opacity(0.95))
                                    .lineLimit(nil)
                                    .padding(14)
                                    .frame(maxWidth: .infinity, alignment: .leading)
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
                                    .padding(.horizontal)
                            }
                            .transition(.opacity.combined(with: .scale))
                        }

                        // 📋 Informations personnelles
                        VStack(spacing: 16) {
                            Text("Personal Information")
                                .font(.headline.bold())
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal)
                            
                            VStack(spacing: 10) {
                                PremiumInfoRow(
                                    icon: "person.fill",
                                    label: "Username",
                                    value: appViewModel.userProfile?.username ?? "-"
                                )
                                
                                PremiumInfoRow(
                                    icon: "envelope.fill",
                                    label: "Email",
                                    value: appViewModel.userProfile?.email ?? "-"
                                )

                                if let gender = appViewModel.userProfile?.gender {
                                    PremiumInfoRow(
                                        icon: "figure.and.child.holdinghands",
                                        label: "Gender",
                                        value: gender == "boy" ? "Male" : "Female"
                                    )
                                }

                                if let dob = appViewModel.userProfile?.dateOfBirth {
                                    PremiumInfoRow(
                                        icon: "calendar",
                                        label: "Birth Date",
                                        value: String(dob.prefix(10))
                                    )
                                }
                            }
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.white.opacity(0.06))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(
                                                LinearGradient(
                                                    colors: [.purple.opacity(0.2), .pink.opacity(0.1)],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                ),
                                                lineWidth: 1.5
                                            )
                                    )
                            )
                            .padding(.horizontal)
                        }

                        // 🌍 Préférences et Paramètres
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Preferences & Settings")
                                .font(.headline.bold())
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal)
                            
                            VStack(spacing: 12) {
                                // 📊 Stats Card
                                NavigationLink(destination: GamificationStatsView()) {
                                    PremiumInfoRow(
                                        icon: "chart.bar.fill",
                                        label: "My Statistics",
                                        value: "View details"
                                    )
                                }
                                
                                // 🏆 Achievements
                                NavigationLink(destination: AchievementsView()) {
                                    PremiumInfoRow(
                                        icon: "trophy.fill",
                                        label: "Achievements",
                                        value: "View all"
                                    )
                                }
                                
                                // 🃏 Collection
                                NavigationLink(destination: CollectionListView()) {
                                    PremiumInfoRow(
                                        icon: "rectangle.stack.fill",
                                        label: "My Collection",
                                        value: "View cards"
                                    )
                                }
                                
                                // 🛡️ Badges
                                NavigationLink(destination: BadgesView()) {
                                    PremiumInfoRow(
                                        icon: "shield.fill", // Using shield as in Android
                                        label: "My Badges",
                                        value: "Equip badge"
                                    )
                                }
                            }
                            .padding(.horizontal)
                            
                            // Followed Actors Link
                            NavigationLink(destination: FollowedActorsAndRumorsView()) {
                                PremiumInfoRow(
                                    icon: "person.2.fill",
                                    label: "Followed Actors",
                                    value: "View all"
                                )
                            }
                            .padding(.horizontal)
                            
                            if hasPreferences {
                                if let country = appViewModel.userProfile?.country, !country.isEmpty {
                                    PremiumInfoRow(
                                        icon: "flag.fill",
                                        label: "Country",
                                        value: country
                                    )
                                    .padding(.horizontal)
                                }

                                // 🎬 Genres favoris
                                if let genres = appViewModel.userProfile?.favoriteGenres, !genres.isEmpty {
                                    VStack(alignment: .leading, spacing: 10) {
                                        HStack(spacing: 8) {
                                            Image(systemName: "film.fill")
                                                .font(.system(size: 14, weight: .semibold))
                                                .foregroundColor(.primaryPurple)
                                            Text("Favorite Genres")
                                                .font(.subheadline.bold())
                                                .foregroundColor(.white)
                                        }
                                        
                                        let genresList = genres.joined(separator: " • ")
                                        Text(genresList)
                                            .font(.system(size: 14, weight: .medium, design: .default))
                                            .foregroundColor(.white.opacity(0.85))
                                            .lineLimit(nil)
                                    }
                                    .padding(12)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(
                                        RoundedRectangle(cornerRadius: 14)
                                            .fill(Color.white.opacity(0.05))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 14)
                                                    .stroke(
                                                        LinearGradient(
                                                            colors: [.cyan.opacity(0.2), .purple.opacity(0.1)],
                                                            startPoint: .topLeading,
                                                            endPoint: .bottomTrailing
                                                        ),
                                                        lineWidth: 1
                                                    )
                                            )
                                    )
                                    .padding(.horizontal)
                                }

                                // 🌐 Langues préférées
                                if let languages = appViewModel.userProfile?.preferredLanguages, !languages.isEmpty {
                                    VStack(alignment: .leading, spacing: 10) {
                                        HStack(spacing: 8) {
                                            Image(systemName: "globe")
                                                .font(.system(size: 14, weight: .semibold))
                                                .foregroundColor(.primaryPurple)
                                            Text("Preferred Languages")
                                                .font(.subheadline.bold())
                                                .foregroundColor(.white)
                                        }
                                        
                                        let languagesList = languages.joined(separator: " • ")
                                        Text(languagesList)
                                            .font(.system(size: 14, weight: .medium, design: .default))
                                            .foregroundColor(.white.opacity(0.85))
                                            .lineLimit(nil)
                                    }
                                    .padding(12)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(
                                        RoundedRectangle(cornerRadius: 14)
                                            .fill(Color.white.opacity(0.05))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 14)
                                                    .stroke(
                                                        LinearGradient(
                                                            colors: [.cyan.opacity(0.2), .purple.opacity(0.1)],
                                                            startPoint: .topLeading,
                                                            endPoint: .bottomTrailing
                                                        ),
                                                        lineWidth: 1
                                                    )
                                            )
                                    )
                                    .padding(.horizontal)
                                }

                                // 📺 Fréquence de visionnage
                                if let frequency = appViewModel.userProfile?.watchFrequency, !frequency.isEmpty {
                                    PremiumInfoRow(
                                        icon: "tv.fill",
                                        label: "Watch Frequency",
                                        value: frequency
                                    )
                                    .padding(.horizontal)
                                }
                            }
                        }
                        .padding(.vertical, 8)

                        // 🚪 Logout Button
                        Button {
                            Task {
                                isLoggingOut = true
                                await appViewModel.logout()
                                isLoggingOut = false
                            }
                        } label: {
                            HStack(spacing: 12) {
                                if isLoggingOut {
                                    ProgressView()
                                        .tint(.white)
                                } else {
                                    Image(systemName: "arrow.right.circle.fill")
                                        .font(.system(size: 18, weight: .semibold))
                                    Text("Log out")
                                        .font(.system(size: 16, weight: .bold, design: .default))
                                }
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(
                                    colors: [.red.opacity(0.85), .red.opacity(0.65)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .cornerRadius(18)
                            .shadow(color: .red.opacity(0.5), radius: 12, x: 0, y: 6)
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 40)
                    }
                    .padding(.top, 20)
                }
            }
        }
    }
    
    private var hasPreferences: Bool {
        (appViewModel.userProfile?.country?.isEmpty ?? true) == false ||
        (appViewModel.userProfile?.favoriteGenres?.isEmpty ?? true) == false ||
        (appViewModel.userProfile?.preferredLanguages?.isEmpty ?? true) == false ||
        (appViewModel.userProfile?.watchFrequency?.isEmpty ?? true) == false
    }
}

// MARK: - Premium Info Row Component
struct PremiumInfoRow: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.primaryPurple)
                .frame(width: 28)
            
            VStack(alignment: .leading, spacing: 3) {
                Text(label)
                    .font(.system(size: 12, weight: .semibold, design: .default))
                    .foregroundColor(.white.opacity(0.65))
                    .tracking(0.3)
                
                Text(value)
                    .font(.system(size: 15, weight: .semibold, design: .default))
                    .foregroundColor(.white.opacity(0.95))
                    .lineLimit(2)
            }
            
            Spacer()
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(Color.white.opacity(0.04))
        .cornerRadius(12)
    }
}

#Preview {
    ProfileView()
        .environmentObject(AppViewModel())
}
