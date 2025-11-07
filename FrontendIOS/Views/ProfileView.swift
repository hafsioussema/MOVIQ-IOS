import SwiftUI

struct ProfileView: View {
    @Environment(\.dismiss) private var dismiss
    
    @State private var userName = "John Doe"
    @State private var userEmail = "john.doe@planora.com"
    @State private var userRole = "Standard User"
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                
                // 👤 Avatar + Nom
                VStack(spacing: 12) {
                    Image(systemName: "person.crop.circle.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 120)
                        .foregroundColor(.primaryPurple)
                    
                    Text(userName)
                        .font(.title2.bold())
                        .foregroundColor(.primaryPurple)
                    
                    Text(userEmail)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .padding(.top, 60)
                
                // 📋 Informations
                VStack(alignment: .leading, spacing: 12) {
                    ProfileRow(title: "Full Name", value: userName)
                    ProfileRow(title: "Email", value: userEmail)
                    ProfileRow(title: "Role", value: userRole)
                }
                .padding()
                .background(Color.white)
                .cornerRadius(20)
                .shadow(color: .black.opacity(0.05), radius: 5)
                .padding(.horizontal)
                
                // ⚙️ Settings / actions
                VStack(alignment: .leading, spacing: 12) {
                    Text("Account Settings")
                        .font(.headline)
                        .foregroundColor(.primaryPurple)
                        .padding(.horizontal)
                    
                    ProfileActionRow(icon: "key.fill", title: "Change Password", color: .orange)
                    ProfileActionRow(icon: "bell.fill", title: "Notification Preferences", color: .blue)
                    ProfileActionRow(icon: "info.circle.fill", title: "About Planora", color: .green)
                }
                
                // 🚪 Déconnexion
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
                        .padding(.horizontal)
                }
                .padding(.bottom, 40)
            }
        }
        .background(Color.lightBackground.ignoresSafeArea())
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ProfileRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .fontWeight(.semibold)
            Spacer()
            Text(value)
                .foregroundColor(.gray)
        }
        .padding(.vertical, 6)
        .padding(.horizontal)
    }
}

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
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: .black.opacity(0.05), radius: 4)
        .padding(.horizontal)
    }
}

#Preview {
    NavigationStack {
        ProfileView()
    }
}
