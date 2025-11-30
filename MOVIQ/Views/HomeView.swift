import SwiftUI
import AVKit

struct HomeView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                // 🎬 Fond vidéo MOVIQ
                VideoBackgroundView(videoName: "background_video")
                    .ignoresSafeArea()
                
                // 🌫️ Voile léger MOVIQ pour lisibilité
                LinearGradient(
                    colors: [
                        Color.black.opacity(0.4),
                        Color.primaryPurple.opacity(0.25)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        
                        // 👋 Header de bienvenue
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Welcome back, 👋")
                                .font(.headline)
                                .foregroundColor(.white.opacity(0.9))
                            
                            Text("Plan your day with MOVIQ")
                                .font(.title.bold())
                                .foregroundColor(.primaryPurple)
                        }
                        .padding(.horizontal)
                        .padding(.top, 60)
                        
                        // 🗓️ Carte de résumé du jour
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Image(systemName: "calendar")
                                    .font(.title2)
                                    .foregroundColor(.white)
                                    .padding(10)
                                    .background(Color.primaryPurple)
                                    .clipShape(Circle())
                                
                                VStack(alignment: .leading) {
                                    Text("Today's Overview")
                                        .font(.headline)
                                    Text("Stay focused and shine with MOVIQ ✨")
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                }
                                Spacer()
                            }
                            
                            Divider().padding(.vertical, 4)
                            
                            HStack {
                                VStack(alignment: .leading) {
                                    Text("Tasks")
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                    Text("5")
                                        .font(.title3.bold())
                                }
                                Spacer()
                                VStack(alignment: .leading) {
                                    Text("Meetings")
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                    Text("2")
                                        .font(.title3.bold())
                                }
                                Spacer()
                                VStack(alignment: .leading) {
                                    Text("Reminders")
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                    Text("3")
                                        .font(.title3.bold())
                                }
                            }
                        }
                        .padding()
                        .background(Color.white.opacity(0.9))
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.1), radius: 6)
                        .padding(.horizontal)
                        
                        // 🔗 Accès rapide MOVIQ
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Quick Actions")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding(.horizontal)
                            
                            VStack(spacing: 12) {
                                HomeActionCard(
                                    icon: "person.crop.circle.fill",
                                    title: "Profile",
                                    subtitle: "View and edit your MOVIQ details",
                                    color: .purple.opacity(0.85)
                                )
                                
                                HomeActionCard(
                                    icon: "calendar.badge.plus",
                                    title: "New Event",
                                    subtitle: "Add something to your MOVIQ planner",
                                    color: .blue.opacity(0.8)
                                )
                                
                                HomeActionCard(
                                    icon: "bell.fill",
                                    title: "Reminders",
                                    subtitle: "Check pending MOVIQ notifications",
                                    color: .orange.opacity(0.8)
                                )
                            }
                        }
                        
                        // 🚪 Navigation vers le profil
                        NavigationLink(destination: ProfileView()) {
                            Text("Go to Profile")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.primaryPurple)
                                .cornerRadius(25)
                                .shadow(radius: 2)
                                .padding(.horizontal)
                        }
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - Carte d’action réutilisable MOVIQ
struct HomeActionCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .foregroundColor(.white)
                .padding(14)
                .background(color)
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.primaryPurple)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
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
    HomeView()
}
