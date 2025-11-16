import SwiftUI

// MARK: - Model
struct NavItem: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let route: String
}

// MARK: - Navigation Items
let bottomNavigationItems: [NavItem] = [
    NavItem(icon: "house.fill",       title: "Home",      route: "home"),
    NavItem(icon: "magnifyingglass",  title: "Discover",  route: "discover"),
    NavItem(icon: "person.3.fill",    title: "Community", route: "community"),
    NavItem(icon: "gamecontroller.fill", title: "Games",  route: "games"),
    NavItem(icon: "person.circle.fill", title: "Profile", route: "profile")
]

// MARK: - Custom Bottom Navigation Bar
struct CustomBottomNavigationBar: View {
    @Binding var selectedRoute: String
    var onPageChange: (String) -> Void

    var body: some View {
        HStack {
            ForEach(bottomNavigationItems) { item in
                VStack(spacing: 4) {
                    Image(systemName: item.icon)
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                    Text(item.title)
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.9))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .onTapGesture {
                    selectedRoute = item.route
                    onPageChange(item.route)
                }
            }
        }
        .padding(.horizontal, 10)
        .padding(.bottom, 8)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.black.opacity(0.35))
                .shadow(color: Color.black.opacity(0.5), radius: 8, y: -2)
        )
        .padding(.horizontal, 8)
    }
}

// MARK: - Main Navigation Controller
struct MainView: View {
    @State private var currentRoute = "home"
    @EnvironmentObject var appViewModel: AppViewModel

    var body: some View {
        NavigationStack {   // ✅ Now the whole app is inside a NavigationStack
            ZStack {
                // 🎬 Global video background
                VideoBackgroundView(videoName: "background_video")
                    .ignoresSafeArea()

                // 🌫️ Overlay for readability
                LinearGradient(
                    colors: [
                        Color.black.opacity(0.45),
                        Color.primaryPurple.opacity(0.25)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {

                    // 🌟 Dynamic content
                    Group {
                        switch currentRoute {
                        case "home":
                            Text("Home")
                                .font(.title2.bold())
                                .foregroundColor(.white)

                        case "discover":
                            Text("Discover")
                                .font(.title2.bold())
                                .foregroundColor(.white)

                        case "community":
                            Text("Community")
                                .font(.title2.bold())
                                .foregroundColor(.white)

                        case "games":
                            // ✅ Plug your Games screen here
                            GamesView()

                        case "profile":
                            ProfileView()
                                .environmentObject(appViewModel)

                        default:
                            Text("Page not found")
                                .foregroundColor(.white)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                    // 🔹 Bottom navigation bar
                    CustomBottomNavigationBar(selectedRoute: $currentRoute) { route in
                        currentRoute = route
                    }
                }
                .edgesIgnoringSafeArea(.bottom)
            }
        }
    }
}

#Preview {
    MainView()
        .environmentObject(AppViewModel())
}
