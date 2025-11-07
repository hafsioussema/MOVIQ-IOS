import SwiftUI

struct HomeView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    
                    // 👋 Header de bienvenue
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Welcome back, 👋")
                            .font(.headline)
                            .foregroundColor(.gray)
                        Text("Plan your day with Planora")
                            .font(.title.bold())
                            .foregroundColor(.primaryPurple)
                    }
                    .padding(.horizontal)
                    .padding(.top, 40)
                    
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
                                Text("Stay focused and productive ✨")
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
                    .background(Color.white)
                    .cornerRadius(20)
                    .shadow(color: .black.opacity(0.05), radius: 6)
                    .padding(.horizontal)
                    
                    // 🔗 Accès rapide
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Quick Actions")
                            .font(.headline)
                            .foregroundColor(.primaryPurple)
                            .padding(.horizontal)
                        
                        VStack(spacing: 12) {
                            HomeActionCard(icon: "person.crop.circle.fill", title: "Profile", subtitle: "View and edit your details", color: .purple.opacity(0.8))
                            HomeActionCard(icon: "calendar.badge.plus", title: "New Event", subtitle: "Add something to your calendar", color: .blue.opacity(0.8))
                            HomeActionCard(icon: "bell.fill", title: "Reminders", subtitle: "Check pending notifications", color: .orange.opacity(0.8))
                        }
                    }
                    
                    // 🚪 Bouton Logout
                    NavigationLink(destination: ProfileView()) {
                        HStack {
                            Spacer()
                            Text("Go to Profile")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.primaryPurple)
                                .cornerRadius(25)
                            Spacer()
                        }
                        .padding(.horizontal)
                    }
                    .padding(.bottom, 40)
                }
            }
            .background(Color.lightBackground.ignoresSafeArea())
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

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
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(.gray.opacity(0.6))
        }
        .padding()
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: .black.opacity(0.05), radius: 4)
        .padding(.horizontal)
    }
}

#Preview {
    HomeView()
}
