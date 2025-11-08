import SwiftUI
import AVKit

struct ProfileView: View {
    @Environment(\.dismiss) private var dismiss
    
    @State private var userName = "John Doe"
    @State private var userEmail = "john.doe@moviq.com"
    @State private var userRole = "Creative Talent"
    
    var body: some View {
        NavigationStack {
            ZStack {
                // 🎬 Fond vidéo animé depuis les Assets
                VideoBackgroundView(videoName: "background_video")
                    .ignoresSafeArea()
                
                // 🌫️ Voile MOVIQ pour lisibilité
                LinearGradient(
                    colors: [
                        Color.black.opacity(0.45),
                        Color.primaryPurple.opacity(0.25)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 32) {
                        
                        // 👤 Avatar + Nom utilisateur
                        VStack(spacing: 12) {
                            Image(systemName: "person.crop.circle.fill")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 120, height: 120)
                                .foregroundColor(.primaryPurple)
                                .shadow(color: .primaryPurple.opacity(0.3), radius: 10, x: 0, y: 5)
                            
                            Text(userName)
                                .font(.title2.bold())
                                .foregroundColor(.white)
                            
                            Text(userEmail)
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.8))
                        }
                        .padding(.top, 60)
                        
                        // 📋 Informations utilisateur
                        VStack(alignment: .leading, spacing: 12) {
                            ProfileRow(title: "Full Name", value: userName)
                            ProfileRow(title: "Email", value: userEmail)
                            ProfileRow(title: "Role", value: userRole)
                        }
                        .padding()
                        .background(Color.white.opacity(0.9))
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.15), radius: 8)
                        .padding(.horizontal)
                        
                        // ⚙️ Section des paramètres MOVIQ
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Account Settings")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding(.horizontal)
                            
                            ProfileActionRow(icon: "key.fill", title: "Change Password", color: .orange)
                            ProfileActionRow(icon: "bell.fill", title: "Notification Preferences", color: .blue)
                            ProfileActionRow(icon: "info.circle.fill", title: "About MOVIQ", color: .green)
                        }
                        
                        // 🚪 Bouton de déconnexion
                        Button {
                            AuthService.shared.logout()
                            dismiss()
                        } label: {
                            Text("Log out")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.red)
                                .cornerRadius(25)
                                .shadow(radius: 4)
                                .padding(.horizontal)
                        }
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - Ligne d’information (Nom / Email / Rôle)
struct ProfileRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .fontWeight(.semibold)
                .foregroundColor(.primaryPurple)
            Spacer()
            Text(value)
                .foregroundColor(.gray)
        }
        .padding(.vertical, 6)
        .padding(.horizontal)
    }
}

// MARK: - Ligne d’action (Change password, etc.)
struct ProfileActionRow: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.white)
                .padding(10)
                .background(color)
                .clipShape(Circle())
            
            Text(title)
                .fontWeight(.medium)
                .foregroundColor(.primaryPurple)
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.gray.opacity(0.6))
        }
        .padding()
        .background(Color.white.opacity(0.9))
        .cornerRadius(15)
        .shadow(color: .black.opacity(0.1), radius: 4)
        .padding(.horizontal)
    }
}

#Preview {
    NavigationStack {
        ProfileView()
    }
}
