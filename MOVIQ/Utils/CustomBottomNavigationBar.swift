import SwiftUI
import AVKit
import UIKit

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

// MARK: - Modifier pour forcer la transparence du NavigationStack
struct TransparentNavigationBarModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(TransparentNavigationController())
            .onAppear {
                // Forcer la transparence complète
                let appearance = UINavigationBarAppearance()
                appearance.configureWithTransparentBackground()
                appearance.backgroundColor = .clear
                appearance.backgroundEffect = nil
                appearance.shadowColor = .clear
                
                UINavigationBar.appearance().standardAppearance = appearance
                UINavigationBar.appearance().scrollEdgeAppearance = appearance
                UINavigationBar.appearance().compactAppearance = appearance
            }
    }
}

// MARK: - UIViewRepresentable pour forcer la transparence du fond
struct TransparentNavigationController: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController {
        let controller = UIViewController()
        controller.view.backgroundColor = .clear
        controller.view.isOpaque = false
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        uiViewController.view.backgroundColor = .clear
        uiViewController.view.isOpaque = false
    }
}

// MARK: - Modifier pour forcer la transparence du NavigationStack
struct TransparentNavigationStackModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(TransparentNavigationStackBackground())
            .onAppear {
                // Forcer la transparence de toutes les vues système
                DispatchQueue.main.async {
                    if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                       let window = windowScene.windows.first {
                        window.backgroundColor = .clear
                        window.isOpaque = false
                        
                        // Trouver et modifier le UINavigationController
                        if let rootViewController = window.rootViewController {
                            findAndMakeTransparent(rootViewController)
                        }
                    }
                }
            }
    }
    
    private func findAndMakeTransparent(_ viewController: UIViewController) {
        viewController.view.backgroundColor = .clear
        viewController.view.isOpaque = false
        
        if let navController = viewController as? UINavigationController {
            navController.view.backgroundColor = .clear
            navController.view.isOpaque = false
        }
        
        for child in viewController.children {
            findAndMakeTransparent(child)
        }
    }
}

// MARK: - Background transparent pour NavigationStack
struct TransparentNavigationStackBackground: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.backgroundColor = .clear
        view.isOpaque = false
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        uiView.backgroundColor = .clear
        uiView.isOpaque = false
    }
}

extension View {
    func transparentNavigationStack() -> some View {
        self.modifier(TransparentNavigationStackModifier())
    }
}

extension View {
    func transparentNavigationBar() -> some View {
        self.modifier(TransparentNavigationBarModifier())
    }
}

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
        .padding(.vertical, 8)
        .padding(.bottom, 8) // Padding pour la safe area en bas
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white.opacity(0.06)) // Même style que RecommandationHomeView pour homogénéité
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.white.opacity(0.03), lineWidth: 0.5) // Bordure subtile comme le header
                )
                .shadow(color: Color.black.opacity(0.2), radius: 8, y: -2)
        )
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Helper function pour rendre toutes les vues transparentes
func makeAllViewsTransparent(_ viewController: UIViewController) {
    viewController.view.backgroundColor = .clear
    viewController.view.isOpaque = false
    
    if let navController = viewController as? UINavigationController {
        navController.view.backgroundColor = .clear
        navController.view.isOpaque = false
        navController.navigationBar.backgroundColor = .clear
        navController.navigationBar.isTranslucent = true
    }
    
    for child in viewController.children {
        makeAllViewsTransparent(child)
    }
    
    // Parcourir toutes les sous-vues
    for subview in viewController.view.subviews {
        subview.backgroundColor = .clear
        subview.isOpaque = false
    }
}

// MARK: - Main Navigation Controller
struct MainView: View {
    @State private var currentRoute = "home"
    @EnvironmentObject var appViewModel: AppViewModel

<<<<<<< HEAD
    @ViewBuilder
    private var contentView: some View {
        switch currentRoute {
        case "home":
            RecommandationHomeView(embeddedInMainView: true)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case "discover":
            // DiscoverView - matching Android's DiscoverScreen
            VStack(spacing: 24) {
                Spacer()
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 80))
                    .foregroundColor(.primaryPurple)
                Text("Discover")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
                Text("Explore new content and opportunities")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.8))
                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(24)
        case "community":
            CommunityFeedView()
                .environmentObject(appViewModel)
        case "games":
            GamesView()
        case "profile":
            ProfileView()
                .environmentObject(appViewModel)
        default:
            Text("Page not found")
                .foregroundColor(.white)
        }
    }

=======
>>>>>>> origin/main
    var body: some View {
        ZStack {
            // 🎬 Fond vidéo global MOVIQ
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea(.all)

            // 🌫️ Voile de lisibilité MOVIQ
            LinearGradient(
                colors: [
                    Color.black.opacity(0.45),
                    Color.primaryPurple.opacity(0.25)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea(.all)

            // Contenu principal avec NavigationStack pour les NavigationLink
            NavigationStack {
                VStack(spacing: 0) {
                    // 🌟 Contenu dynamique selon la page sélectionnée
<<<<<<< HEAD
                    contentView
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.clear) // Assurer que le fond est transparent
=======
                    Group {
                        switch currentRoute {
                        case "home":
                            RecommandationHomeView(embeddedInMainView: true)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        case "discover":
                            DiscoverView(currentRoute: $currentRoute)
                        case "community":
                            CommunityHubView()
                            .environmentObject(appViewModel)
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
                    .background(Color.clear) // Assurer que le fond est transparent
>>>>>>> origin/main

                    // 🔹 Barre de navigation inférieure (fixe en bas)
                    CustomBottomNavigationBar(selectedRoute: $currentRoute) { route in
                        currentRoute = route
                    }
                    .frame(height: 80) // Hauteur fixe pour la barre
                }
                .background(Color.clear) // Assurer que le VStack est transparent
                .edgesIgnoringSafeArea(.bottom)
                .navigationBarTitleDisplayMode(.inline)
                .toolbarBackground(.hidden, for: .navigationBar)
                .transparentNavigationBar() // Modifier personnalisé pour forcer la transparence
            }
            .background(Color.clear) // NavigationStack transparent
            .scrollContentBackground(.hidden)
<<<<<<< HEAD
            .edgesIgnoringSafeArea(.bottom)
=======
>>>>>>> origin/main
            .transparentNavigationStack() // Forcer la transparence du NavigationStack
            .onAppear {
                // Forcer la transparence immédiatement
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                       let window = windowScene.windows.first,
                       let rootViewController = window.rootViewController {
                        makeAllViewsTransparent(rootViewController)
                    }
                }
<<<<<<< HEAD
                
            }
=======
            }                .edgesIgnoringSafeArea(.bottom)

>>>>>>> origin/main
        }
    }
}

#Preview {
    MainView()
        .environmentObject(AppViewModel())
}
