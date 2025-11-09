import SwiftUI
import AVKit

struct ProfileView: View {
    @EnvironmentObject var appViewModel: AppViewModel
    @State private var isLoggingOut = false

    // Valeurs fallback
    @State private var defaultAvatarBoy = "https://avatar.iran.liara.run/public/boy"
    @State private var defaultAvatarGirl = "https://avatar.iran.liara.run/public/girl"

    var body: some View {
        NavigationStack {
            ZStack {
                // 🎬 Fond vidéo MOVIQ
                VideoBackgroundView(videoName: "background_video")
                    .ignoresSafeArea()

                // 🌫️ Voile lisibilité
                LinearGradient(
                    colors: [
                        Color.black.opacity(0.45),
                        Color.primaryPurple.opacity(0.25)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 30) {
                        // 👤 Avatar + Nom
                        VStack(spacing: 16) {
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
                                // Halo violet
                                Circle()
                                    .stroke(
                                        AngularGradient(colors: [.purple, .pink, .purple], center: .center),
                                        lineWidth: 5
                                    )
                                    .frame(width: 160, height: 160)
                                    .shadow(color: .purple.opacity(0.6), radius: 15)

                                AsyncImage(url: avatarURL) { phase in
                                    if let image = phase.image {
                                        image
                                            .resizable()
                                            .scaledToFill()
                                    } else if phase.error != nil {
                                        Image(systemName: "person.fill")
                                            .resizable()
                                            .scaledToFit()
                                            .padding(30)
                                            .foregroundColor(.white.opacity(0.5))
                                    } else {
                                        ProgressView().tint(.white)
                                    }
                                }
                                .frame(width: 140, height: 140)
                                .clipShape(Circle())
                            }

                            Text(appViewModel.userProfile?.username ?? "User")
                                .font(.title.bold())
                                .foregroundColor(.white)

                            Text(appViewModel.userProfile?.email ?? "")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.8))
                        }
                        .padding(.top, 60)

                        // 💬 Bio
                        if let bio = appViewModel.userProfile?.bio {
                            Text("“\(bio)”")
                                .font(.callout.italic())
                                .foregroundColor(.white.opacity(0.8))
                                .padding(.horizontal)
                                .multilineTextAlignment(.center)
                                .transition(.opacity)
                        }

                        // 📋 Informations utilisateur (comme Android)
                        VStack(spacing: 12) {
                            GlassRow(icon: "person.fill", label: "Username", value: appViewModel.userProfile?.username ?? "-")
                            GlassRow(icon: "envelope.fill", label: "Email", value: appViewModel.userProfile?.email ?? "-")

                            if let gender = appViewModel.userProfile?.gender {
                                GlassRow(icon: "figure.and.child.holdinghands", label: "Gender", value: gender == "boy" ? "Male" : "Female")
                            }

                            if let dob = appViewModel.userProfile?.dateOfBirth {
                                GlassRow(icon: "calendar", label: "Date of Birth", value: String(dob.prefix(10)))
                            }

                            if let bio = appViewModel.userProfile?.bio {
                                GlassRow(icon: "quote.bubble.fill", label: "Bio", value: bio)
                            }
                        }
                        .padding(.horizontal)

                        // 🚪 Logout
                        Button {
                            Task {
                                isLoggingOut = true
                                await appViewModel.logout()
                                isLoggingOut = false
                            }
                        } label: {
                            HStack {
                                if isLoggingOut {
                                    ProgressView().tint(.white)
                                } else {
                                    Label("Log out", systemImage: "arrow.right.circle.fill")
                                        .font(.headline.bold())
                                }
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    colors: [.red.opacity(0.8), .red.opacity(0.6)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .cornerRadius(25)
                            .shadow(color: .red.opacity(0.3), radius: 8)
                            .padding(.horizontal)
                        }
                        .disabled(isLoggingOut)
                        .padding(.bottom, 50)
                    }
                }
            }
        }
    }
}

// MARK: - Carte d'information translucide
struct GlassRow: View {
    var icon: String
    var label: String
    var value: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.white)
                .padding(10)
                .background(.ultraThinMaterial)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .font(.footnote)
                    .foregroundColor(.white.opacity(0.6))
                Text(value)
                    .font(.body.bold())
                    .foregroundColor(.white)
            }

            Spacer()
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(20)
        .shadow(color: .white.opacity(0.1), radius: 5)
    }
}

#Preview {
    NavigationStack {
        ProfileView()
            .environmentObject(AppViewModel())
    }
}
