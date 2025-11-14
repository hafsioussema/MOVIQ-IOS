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
            viewModel.getUserProfile()
            viewModel.getUserTasteProfile()
            viewModel.getViewingStatistics()
            viewModel.getTrendingMovies(timeframe: "week", limit: 5)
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
                    Image(systemName: "sparkles")
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundColor(.yellow)
                        .shadow(color: .yellow.opacity(0.5), radius: 5, x: 0, y: 2)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Recommandations")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)
                        
                        Text("Découvrez des films adaptés à votre humeur")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.85))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, embeddedInMainView ? 15 : 25)
                .padding(.bottom, 15)
                .opacity(isAppeared ? 1 : 0)
                .offset(y: isAppeared ? 0 : 20)
                .animation(.easeOut(duration: 0.5).delay(0.1), value: isAppeared)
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
                    // Section "Pour vous" - Recommandations personnalisées
                    personalizedSection
                        .padding(.top, 10)
                        .opacity(isAppeared ? 1 : 0)
                        .offset(y: isAppeared ? 0 : 20)
                        .animation(.easeOut(duration: 0.5).delay(0.25), value: isAppeared)
                    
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
                    
                    // Section Statistiques rapides
                    if let stats = viewModel.viewingStats {
                        statisticsSection(stats: stats)
                            .padding(.top, 10)
                            .opacity(isAppeared ? 1 : 0)
                            .offset(y: isAppeared ? 0 : 20)
                            .animation(.easeOut(duration: 0.5).delay(0.35), value: isAppeared)
                    } else {
                        // Placeholder si pas de stats
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Vos statistiques")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding(.horizontal, 16)
                            
                            HStack(spacing: 12) {
                                statCard(icon: "film.fill", label: "Films", value: "0", color: .blue)
                                statCard(icon: "star.fill", label: "Moyenne", value: "0.0", color: .yellow)
                                statCard(icon: "flame.fill", label: "Streak", value: "0j", color: .orange)
                            }
                            .padding(.horizontal, 16)
                        }
                        .padding(.top, 10)
                        .opacity(isAppeared ? 1 : 0)
                        .offset(y: isAppeared ? 0 : 20)
                        .animation(.easeOut(duration: 0.5).delay(0.35), value: isAppeared)
                    }
                    
                    // Section des catégories populaires
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Text("Catégories populaires")
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            Spacer()
                            
                            Image(systemName: "sparkles")
                                .foregroundColor(.yellow)
                                .font(.caption)
                        }
                        .padding(.horizontal, 16)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(["Action", "Comédie", "Drame", "Science-fiction", "Horreur", "Animation"], id: \.self) { category in
                                    HStack(spacing: 6) {
                                        Image(systemName: getCategoryIcon(category))
                                            .font(.caption)
                                        
                                        Text(category)
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                    }
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 10)
                                    .background(
                                        LinearGradient(
                                            colors: [
                                                Color.white.opacity(0.12),
                                                Color.white.opacity(0.05)
                                            ],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .foregroundColor(.white)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.white.opacity(0.1), lineWidth: 1)
                                    )
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                    .padding(.top, 15)
                    .opacity(isAppeared ? 1 : 0)
                    .offset(y: isAppeared ? 0 : 20)
                    .animation(.easeOut(duration: 0.5).delay(0.4), value: isAppeared)
                    
                    // Section des tendances
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(spacing: 8) {
                            Image(systemName: "flame.fill")
                                .foregroundColor(.orange)
                                .font(.caption)
                            
                            Text("Tendances actuelles")
                                .font(.headline)
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 16)
                        
                        // Cartes de films tendances
                        if viewModel.isTrendingLoading {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 14) {
                                    ForEach(0..<3) { _ in
                                        trendingMovieCard()
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 4)
                            }
                        } else if viewModel.trendingMovies.isEmpty {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 14) {
                                    ForEach(0..<3) { _ in
                                        trendingMovieCard()
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 4)
                            }
                        } else {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 14) {
                                    ForEach(viewModel.trendingMovies, id: \.id) { movie in
                                        NavigationLink(destination: MovieDetailView(movie: movie)) {
                                            trendingMovieCardWithData(movie)
                                        }
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 4)
                            }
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
    
    // Section Statistiques rapides
    private func statisticsSection(stats: ViewingStatistics) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Vos statistiques")
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 16)
            
            HStack(spacing: 12) {
                statCard(icon: "film.fill", label: "Films", value: "\(stats.totalMoviesWatched)", color: .blue)
                statCard(icon: "star.fill", label: "Moyenne", value: "\(String(format: "%.1f", stats.averageRating))", color: .yellow)
                statCard(icon: "flame.fill", label: "Streak", value: "\(stats.streakDays)j", color: .orange)
            }
            .padding(.horizontal, 16)
        }
    }
    
    // Carte statistique individuelle
    private func statCard(icon: String, label: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.caption)
                Text(label)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
            }
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(color.opacity(0.1))
        .cornerRadius(10)
    }
    
    // Fonction pour obtenir l'icône de la catégorie
    private func getCategoryIcon(_ category: String) -> String {
        switch category.lowercased() {
        case "action":
            return "bolt.fill"
        case "comédie":
            return "face.smiling"
        case "drame":
            return "heart.fill"
        case "science-fiction":
            return "sparkles"
        case "horreur":
            return "skull.fill"
        case "animation":
            return "star.fill"
        default:
            return "film"
        }
    }
    
    // Carte de film tendance (placeholder)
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
    
    // Carte de film tendance avec données réelles - Améliorée
    private func trendingMovieCardWithData(_ movie: Movie) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            // Affiche du film avec overlay
            ZStack(alignment: .topTrailing) {
                if let posterUrl = movie.posterUrl, let url = URL(string: posterUrl) {
                    AsyncImage(url: url) { phase in
                        Group {
                            switch phase {
                            case .success(let image):
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 150, height: 220)
                                    .clipped()
                                    .cornerRadius(14)
                            case .empty:
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(LinearGradient(
                                        colors: [Color.gray.opacity(0.3), Color.gray.opacity(0.1)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    ))
                                    .frame(width: 150, height: 220)
                                    .overlay(
                                        ProgressView()
                                            .tint(.white)
                                    )
                            default:
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(LinearGradient(
                                        colors: [Color.gray.opacity(0.3), Color.gray.opacity(0.1)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    ))
                                    .frame(width: 150, height: 220)
                                    .overlay(
                                        Image(systemName: "photo")
                                            .font(.largeTitle)
                                            .foregroundColor(.white.opacity(0.3))
                                    )
                            }
                        }
                    }
                } else {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(LinearGradient(
                            colors: [Color.gray.opacity(0.3), Color.gray.opacity(0.1)],
                            startPoint: .top,
                            endPoint: .bottom
                        ))
                        .frame(width: 150, height: 220)
                        .overlay(
                            Image(systemName: "film")
                                .font(.largeTitle)
                                .foregroundColor(.white.opacity(0.3))
                        )
                }
                
                // Badge de note
                VStack(spacing: 2) {
                    Image(systemName: "star.fill")
                        .font(.caption2)
                        .foregroundColor(.yellow)
                    
                    Text(String(format: "%.1f", movie.rating))
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
                .frame(width: 40, height: 40)
                .background(Color.black.opacity(0.6))
                .cornerRadius(8)
                .padding(8)
            }
            
            // Titre - hauteur fixe pour l'alignement
            Text(movie.title)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .lineLimit(2)
                .frame(height: 40, alignment: .topLeading)
            
            // Genres
            if !movie.genre.isEmpty {
                HStack(spacing: 4) {
                    ForEach(movie.genre.prefix(2), id: \.self) { genre in
                        Text(genre)
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.7))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(4)
                    }
                }
                .frame(height: 20, alignment: .topLeading)
            }
            
            Spacer()
        }
        .frame(width: 150, alignment: .topLeading)
    }
    
    // Section "Pour vous" - Recommandations personnalisées
    private var personalizedSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            personalizedHeader
            
            if viewModel.personalizedMovies.isEmpty && !viewModel.isPersonalizedLoading {
                // Placeholder si pas de films
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        ForEach(0..<3) { _ in
                            trendingMovieCard()
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 4)
                }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        ForEach(viewModel.personalizedMovies, id: \.id) { movie in
                            NavigationLink(destination: MovieDetailView(movie: movie)) {
                                trendingMovieCardWithData(movie)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 4)
                }
            }
        }
    }
    
    // En-tête de la section "Pour vous"
    private var personalizedHeader: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: "heart.fill")
                    .foregroundColor(.red)
                    .font(.caption)
                
                Text("Pour vous")
                    .font(.headline)
                    .foregroundColor(.white)
                
                if let genres = viewModel.userProfile?.favoriteGenres, !genres.isEmpty {
                    Text("• \(genres.prefix(2).joined(separator: ", "))")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }
                
                Spacer()
            }
            
            // Affiche la raison de la première recommandation
            if let firstMovie = viewModel.personalizedMovies.first,
               let reason = firstMovie.recommendationReason {
                Text(reason)
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.7))
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, 16)
    }
}

#Preview {
    RecommandationHomeView()
        .preferredColorScheme(.dark)
}