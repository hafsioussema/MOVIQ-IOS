import SwiftUI
import AVKit

struct RecommandationHomeView: View {
    @StateObject private var viewModel = RecommendationViewModel()
    @State private var showSettingsAlert = false
    @State private var isAppeared = false
    var embeddedInMainView: Bool = false
    
    // Gradients personnalisés pour les cartes
    private let gradients: [[Color]] = [
        [Color(red: 0.5, green: 0.2, blue: 0.8), Color(red: 0.9, green: 0.3, blue: 0.5)], // Violet à rose
        [Color(red: 0.2, green: 0.6, blue: 1.0), Color(red: 0.1, green: 0.3, blue: 0.8)], // Bleu clair à bleu foncé
        [Color(red: 1.0, green: 0.6, blue: 0.2), Color(red: 0.9, green: 0.2, blue: 0.3)], // Orange à rouge
        [Color(red: 0.2, green: 0.8, blue: 0.6), Color(red: 0.1, green: 0.4, blue: 0.8)], // Turquoise à bleu
        [Color(red: 0.8, green: 0.2, blue: 0.8), Color(red: 0.4, green: 0.2, blue: 0.8)]  // Violet à indigo
    ]
    
    var body: some View {
        Group {
            if embeddedInMainView {
                contentView
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.clear)
                    .ignoresSafeArea(.container, edges: .bottom)
            } else {
                NavigationStack {
                    ZStack {
                        // Fond vidéo et dégradé
                        VideoBackgroundView(videoName: "background_video")
                            .ignoresSafeArea()
                        
                        LinearGradient(
                            colors: [
                                Color.black.opacity(0.5),
                                Color.purple.opacity(0.3)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .ignoresSafeArea()
                        
                        contentView
                    }
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button(action: { showSettingsAlert = true }) {
                                Image(systemName: "gearshape.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(.white)
                                    .padding(8)
                                    .background(Circle().fill(Color.white.opacity(0.1)))
                            }
                        }
                    }
                }
            }
        }
        .onAppear {
            viewModel.getUserTasteProfile()
            viewModel.getViewingStatistics()
            withAnimation(.easeOut(duration: 0.5)) {
                isAppeared = true
            }
        }
    }
    
    private var contentView: some View {
        VStack(spacing: 0) {
            // En-tête
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text("🎬")
                        .font(.system(size: 36))
                        .shadow(color: .white.opacity(0.5), radius: 5, x: 0, y: 2)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Recommandations")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)
                        
                        Text("Découvrez des films adaptés à votre humeur")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.9))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, embeddedInMainView ? 15 : 25)
                .padding(.bottom, 10)
                .opacity(isAppeared ? 1 : 0)
                .offset(y: isAppeared ? 0 : 20)
                .animation(.easeOut(duration: 0.5).delay(0.1), value: isAppeared)
                
                // Barre de recherche
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.white.opacity(0.7))
                    Text("Rechercher un film, une série...")
                        .foregroundColor(.white.opacity(0.7))
                        .font(.subheadline)
                    Spacer()
                }
                .padding(12)
                .background(Color.white.opacity(0.1))
                .cornerRadius(12)
                .padding(.horizontal, 20)
                .padding(.bottom, 15)
                .opacity(isAppeared ? 1 : 0)
                .offset(y: isAppeared ? 0 : 20)
                .animation(.easeOut(duration: 0.5).delay(0.2), value: isAppeared)
            }
            .background(
                LinearGradient(
                    colors: [
                        Color.black.opacity(0.6),
                        Color.clear
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .edgesIgnoringSafeArea(.top)
            )
            .padding(.bottom, 10)
            
            // Contenu défilant
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Section des fonctionnalités principales (grille compacte, icônes SF Symbols)
                    let columns = [
                        GridItem(.flexible(), spacing: 14),
                        GridItem(.flexible(), spacing: 14)
                    ]
                    LazyVGrid(columns: columns, spacing: 14) {
                        NavigationLink(destination: SuggestionView()) {
                            IconFeatureCard(
                                systemIcon: "brain.head.profile",
                                title: "Suggestion",
                                subtitle: "Film personnalisé",
                                gradient: gradients[0],
                                height: 130
                            )
                        }
                        .buttonStyle(ScaleButtonStyle())

                        NavigationLink(destination: ChatbotView()) {
                            IconFeatureCard(
                                systemIcon: "bubble.left.and.bubble.right",
                                title: "Assistant IA",
                                subtitle: "Conseils personnalisés",
                                gradient: gradients[1],
                                height: 130
                            )
                        }
                        .buttonStyle(ScaleButtonStyle())

                        NavigationLink(destination: VisionView()) {
                            IconFeatureCard(
                                systemIcon: "camera.viewfinder",
                                title: "Analyse",
                                subtitle: "Reconnaissance d'images",
                                gradient: gradients[2],
                                height: 130
                            )
                        }
                        .buttonStyle(ScaleButtonStyle())

                        NavigationLink(destination: StatsView()) {
                            IconFeatureCard(
                                systemIcon: "chart.bar.fill",
                                title: "Statistiques",
                                subtitle: "Vos tendances",
                                gradient: gradients[3],
                                height: 130
                            )
                        }
                        .buttonStyle(ScaleButtonStyle())

                    }
                    .padding(.horizontal, 16)
                    .padding(.horizontal, 16)
                    .opacity(isAppeared ? 1 : 0)
                    .offset(y: isAppeared ? 0 : 20)
                    .animation(.easeOut(duration: 0.5).delay(0.3), value: isAppeared)
                    
                    // Section des catégories populaires
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Catégories populaires")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(["Action", "Comédie", "Drame", "Science-fiction", "Horreur", "Animation"], id: \.self) { category in
                                    Text(category)
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 8)
                                        .background(Color.white.opacity(0.1))
                                        .foregroundColor(.white)
                                        .cornerRadius(20)
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                    .padding(.top, 10)
                    .opacity(isAppeared ? 1 : 0)
                    .offset(y: isAppeared ? 0 : 20)
                    .animation(.easeOut(duration: 0.5).delay(0.4), value: isAppeared)
                    
                    // Section des tendances
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Tendances actuelles")
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            Spacer()
                            
                            Button("Tout voir") {
                                // Action pour voir plus
                            }
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.8))
                        }
                        .padding(.horizontal, 16)
                        
                        // Exemple de cartes de films tendances
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 16) {
                                ForEach(0..<5) { _ in
                                    trendingMovieCard()
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                    .padding(.top, 20)
                    .opacity(isAppeared ? 1 : 0)
                    .offset(y: isAppeared ? 0 : 20)
                    .animation(.easeOut(duration: 0.5).delay(0.5), value: isAppeared)
                    
                    // Espace en bas pour la barre de navigation
                    Spacer()
                        .frame(height: embeddedInMainView ? 90 : 110)
                }
                .padding(.bottom, 20)
            }
            .scrollContentBackground(.hidden)
            .background(Color.clear)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.clear)
        .ignoresSafeArea(.container, edges: .bottom)
    }
    
    // Images d'arrière-plan pour chaque carte
    private let cardBackgrounds = [
        "https://image.tmdb.org/t/p/w500/8Y43POKjjKDGI9MH89NW0X84qPFG.jpg", // Exemple d'affiche de film
        "https://image.tmdb.org/t/p/w500/q6y0Go1tsGEsmtFryDOJo3dEmqu.jpg",
        "https://image.tmdb.org/t/p/w500/9dKCeggAYgb5uNXGxiKTp1eOQfK.jpg",
        "https://image.tmdb.org/t/p/w500/1X7OF3bOEXswD0zDEZQf8sY0y8Q.jpg",
        "https://image.tmdb.org/t/p/w500/1XDDXPXGiI8id7MrU2DcS3OVZ7b.jpg"
    ]
    
    // Fonction pour créer une carte avec image d'arrière-plan
    private func featureCard<Destination: View>(
        icon: String,
        title: String,
        subtitle: String,
        gradient: [Color],
        destination: Destination,
        backgroundIndex: Int
    ) -> some View {
        let imageUrl = cardBackgrounds[backgroundIndex % cardBackgrounds.count]
        
        return NavigationLink(destination: destination) {
            ZStack {
                // Image d'arrière-plan
                if let url = URL(string: imageUrl) {
                    AsyncImage(url: url) { phase in
                        Group {
                            switch phase {
                            case .success(let image):
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                                    .clipped()
                            case .empty:
                                ProgressView()
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                                    .background(gradient[0].opacity(0.3))
                            default:
                                LinearGradient(
                                    gradient: Gradient(colors: gradient),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            }
                        }
                    }
                } else {
                    LinearGradient(
                        gradient: Gradient(colors: gradient),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
                
                // Contenu de la carte
                VStack(alignment: .leading, spacing: 8) {
                    Text(icon)
                        .font(.largeTitle)
                        .foregroundColor(.white)
                    
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
            .frame(width: 140, height: 200)
            .background(Color.white.opacity(0.1))
            .cornerRadius(12)
        }
    }
    
    // Carte de film tendance
    private func trendingMovieCard() -> some View {
        VStack(alignment: .leading, spacing: 8) {
            RoundedRectangle(cornerRadius: 12)
                .fill(LinearGradient(
                    colors: [Color.gray.opacity(0.3), Color.gray.opacity(0.1)],
                    startPoint: .top,
                    endPoint: .bottom
                ))
                .frame(width: 140, height: 200)
                .overlay(
                    Image(systemName: "film")
                        .font(.largeTitle)
                        .foregroundColor(.white.opacity(0.3))
                )
            
            Text("Titre du film")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.white)
                .lineLimit(1)
            
            HStack(spacing: 4) {
                Image(systemName: "star.fill")
                    .foregroundColor(.yellow)
                    .font(.caption)
                
                Text("4.8")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
            }
        }
        .frame(width: 140)
    }
}

#Preview {
    RecommandationHomeView()
        .preferredColorScheme(.dark)
}
