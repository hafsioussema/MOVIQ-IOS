import SwiftUI
import AVKit

struct RecommandationHomeView: View {
    @StateObject private var viewModel = RecommendationViewModel()
    @State private var showSettingsAlert = false
    @State private var isAppeared = false
    var embeddedInMainView: Bool = false
    
    // Gradients améliorés avec plus de profondeur
    private let gradients: [[Color]] = [
        [Color(red: 0.4, green: 0.2, blue: 0.9), Color(red: 0.95, green: 0.25, blue: 0.6)],
        [Color(red: 0.1, green: 0.5, blue: 1.0), Color(red: 0.05, green: 0.25, blue: 0.85)],
        [Color(red: 1.0, green: 0.5, blue: 0.15), Color(red: 0.95, green: 0.15, blue: 0.35)],
        [Color(red: 0.15, green: 0.85, blue: 0.65), Color(red: 0.05, green: 0.45, blue: 0.85)],
        [Color(red: 0.85, green: 0.15, blue: 0.85), Color(red: 0.35, green: 0.15, blue: 0.9)]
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
                        VideoBackgroundView(videoName: "background_video")
                            .ignoresSafeArea()
                        
                        LinearGradient(
                            colors: [
                                Color.black.opacity(0.6),
                                Color.purple.opacity(0.4),
                                Color.black.opacity(0.7)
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
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [.white, .white.opacity(0.8)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .padding(10)
                                    .background(
                                        Circle()
                                            .fill(Color.white.opacity(0.15))
                                            .shadow(color: .white.opacity(0.2), radius: 8, x: 0, y: 4)
                                    )
                                    .overlay(
                                        Circle()
                                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                                    )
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
            // En-tête premium avec effet glassmorphism
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .center, spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color.yellow.opacity(0.3), Color.orange.opacity(0.2)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 56, height: 56)
                            .blur(radius: 10)
                        
                        Image(systemName: "sparkles")
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.yellow, .orange],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: .yellow.opacity(0.6), radius: 10, x: 0, y: 4)
                    }
                    
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Recommandations")
                            .font(.system(size: 30, weight: .black, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.white, .white.opacity(0.9)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .shadow(color: .black.opacity(0.4), radius: 4, x: 0, y: 2)
                        
                        Text("Découvrez des films adaptés à votre humeur")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, embeddedInMainView ? 18 : 28)
                .padding(.bottom, 18)
                .opacity(isAppeared ? 1 : 0)
                .offset(y: isAppeared ? 0 : -30)
                .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1), value: isAppeared)
            }
            .background(
                ZStack {
                    LinearGradient(
                        colors: [
                            Color.black.opacity(0.7),
                            Color.clear
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    
                    Rectangle()
                        .fill(Color.white.opacity(0.05))
                        .blur(radius: 20)
                }
                .edgesIgnoringSafeArea(.top)
            )
            .padding(.bottom, 12)
            
            // Contenu défilant
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Section "Pour vous"
                    personalizedSection
                        .padding(.top, 8)
                        .opacity(isAppeared ? 1 : 0)
                        .offset(y: isAppeared ? 0 : 30)
                        .animation(.spring(response: 0.7, dampingFraction: 0.8).delay(0.2), value: isAppeared)

                    
                    
                    
                    VStack(spacing: 8) {
                            // Ligne avec effet de brillance
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color.clear,
                                            Color.white.opacity(0.2),
                                            Color.white.opacity(0.4),
                                            Color.white.opacity(0.2),
                                            Color.clear
                                        ],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(height: 2)
                                .padding(.horizontal, 50)
                            
                            // Icône centrale
                            Image(systemName: "arrow.down")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white.opacity(0.5))
                                .padding(8)
                                .background(
                                    Circle()
                                        .fill(Color.white.opacity(0.1))
                                )
                        }
                        .opacity(isAppeared ? 1 : 0)
                        .offset(y: isAppeared ? 0 : 15)
                        .animation(.spring(response: 0.7, dampingFraction: 0.8).delay(0.25), value: isAppeared)
                    
                    
                    
                    
                    // Grille des fonctionnalités avec effet de parallaxe
                    let columns = [
                        GridItem(.flexible(), spacing: 16),
                        GridItem(.flexible(), spacing: 16)
                    ]
                    LazyVGrid(columns: columns, spacing: 16) {
                        NavigationLink(destination: SuggestionView()) {
                            IconFeatureCard(
                                systemIcon: "brain.head.profile",
                                title: "Suggestion",
                                subtitle: "Film personnalisé",
                                gradient: gradients[0],
                                height: 140
                            )
                        }
                        .buttonStyle(EnhancedScaleButtonStyle())

                        NavigationLink(destination: ChatbotView()) {
                            IconFeatureCard(
                                systemIcon: "bubble.left.and.bubble.right",
                                title: "Assistant IA",
                                subtitle: "Conseils personnalisés",
                                gradient: gradients[1],
                                height: 140
                            )
                        }
                        .buttonStyle(EnhancedScaleButtonStyle())

                        NavigationLink(destination: VisionView()) {
                            IconFeatureCard(
                                systemIcon: "camera.viewfinder",
                                title: "Analyse",
                                subtitle: "Reconnaissance d'images",
                                gradient: gradients[2],
                                height: 140
                            )
                        }
                        .buttonStyle(EnhancedScaleButtonStyle())

                        NavigationLink(destination: StatsView()) {
                            IconFeatureCard(
                                systemIcon: "chart.bar.fill",
                                title: "Statistiques",
                                subtitle: "Vos tendances",
                                gradient: gradients[3],
                                height: 140
                            )
                        }
                        .buttonStyle(EnhancedScaleButtonStyle())
                    }
                    .padding(.horizontal, 20)
                    .opacity(isAppeared ? 1 : 0)
                    .offset(y: isAppeared ? 0 : 30)
                    .animation(.spring(response: 0.7, dampingFraction: 0.8).delay(0.3), value: isAppeared)
                    
                    // Statistiques avec design moderne
                    if let stats = viewModel.viewingStats {
                        enhancedStatisticsSection(stats: stats)
                            .padding(.top, 8)
                            .opacity(isAppeared ? 1 : 0)
                            .offset(y: isAppeared ? 0 : 30)
                            .animation(.spring(response: 0.7, dampingFraction: 0.8).delay(0.35), value: isAppeared)
                    } else {
                        enhancedStatisticsPlaceholder()
                            .padding(.top, 8)
                            .opacity(isAppeared ? 1 : 0)
                            .offset(y: isAppeared ? 0 : 30)
                            .animation(.spring(response: 0.7, dampingFraction: 0.8).delay(0.35), value: isAppeared)
                    }
                    
                    // Catégories avec design amélioré
                    enhancedCategoriesSection()
                        .padding(.top, 12)
                        .opacity(isAppeared ? 1 : 0)
                        .offset(y: isAppeared ? 0 : 30)
                        .animation(.spring(response: 0.7, dampingFraction: 0.8).delay(0.4), value: isAppeared)
                    
                    // Tendances avec design premium
                    enhancedTrendingSection()
                        .padding(.top, 16)
                        .opacity(isAppeared ? 1 : 0)
                        .offset(y: isAppeared ? 0 : 30)
                        .animation(.spring(response: 0.7, dampingFraction: 0.8).delay(0.5), value: isAppeared)
                    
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
    
    // MARK: - Sections améliorées
    
    private var personalizedSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.red.opacity(0.4), Color.clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: 20
                            )
                        )
                        .frame(width: 32, height: 32)
                        .blur(radius: 8)
                    
                    Image(systemName: "heart.fill")
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.red, .pink],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .font(.system(size: 16, weight: .bold))
                        .shadow(color: .red.opacity(0.5), radius: 8, x: 0, y: 4)
                }
                
                Text("Pour vous")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                if let genres = viewModel.userProfile?.favoriteGenres, !genres.isEmpty {
                    Text("• \(genres.prefix(2).joined(separator: ", "))")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(Color.white.opacity(0.1))
                        )
                }
                
                Spacer()
            }
            .padding(.horizontal, 20)
            
            if viewModel.personalizedMovies.isEmpty && !viewModel.isPersonalizedLoading {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(0..<3) { _ in
                            enhancedMovieCardPlaceholder()
                        }
                    }
                    .padding(.horizontal, 20)
                }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(viewModel.personalizedMovies, id: \.id) { movie in
                            NavigationLink(destination: MovieDetailView(movie: movie)) {
                                enhancedMovieCard(movie)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
    }
    
    private func enhancedStatisticsSection(stats: ViewingStatistics) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.cyan, .blue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .font(.system(size: 16, weight: .bold))
                    .shadow(color: .cyan.opacity(0.5), radius: 8, x: 0, y: 4)
                
                Text("Vos statistiques")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 20)
            
            HStack(spacing: 14) {
                enhancedStatCard(
                    icon: "film.fill",
                    label: "Films",
                    value: "\(stats.totalMoviesWatched)",
                    color: .blue,
                    accentColor: .cyan
                )
                enhancedStatCard(
                    icon: "star.fill",
                    label: "Moyenne",
                    value: String(format: "%.1f", stats.averageRating),
                    color: .yellow,
                    accentColor: .orange
                )
                enhancedStatCard(
                    icon: "flame.fill",
                    label: "Streak",
                    value: "\(stats.streakDays)j",
                    color: .orange,
                    accentColor: .red
                )
            }
            .padding(.horizontal, 20)
        }
    }
    
    private func enhancedStatisticsPlaceholder() -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.cyan, .blue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .font(.system(size: 16, weight: .bold))
                
                Text("Vos statistiques")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 20)
            
            HStack(spacing: 14) {
                enhancedStatCard(icon: "film.fill", label: "Films", value: "0", color: .blue, accentColor: .cyan)
                enhancedStatCard(icon: "star.fill", label: "Moyenne", value: "0.0", color: .yellow, accentColor: .orange)
                enhancedStatCard(icon: "flame.fill", label: "Streak", value: "0j", color: .orange, accentColor: .red)
            }
            .padding(.horizontal, 20)
        }
    }
    
    private func enhancedStatCard(icon: String, label: String, value: String, color: Color, accentColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [color.opacity(0.3), color.opacity(0.1)],
                            center: .center,
                            startRadius: 0,
                            endRadius: 20
                        )
                    )
                    .frame(width: 36, height: 36)
                
                Image(systemName: icon)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [color, accentColor],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .font(.system(size: 16, weight: .bold))
                    .shadow(color: color.opacity(0.5), radius: 8, x: 0, y: 4)
            }
            
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.white.opacity(0.6))
                .textCase(.uppercase)
                .tracking(0.5)
            
            Text(value)
                .font(.system(size: 24, weight: .black, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.white, .white.opacity(0.9)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            colors: [color.opacity(0.15), color.opacity(0.08)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        LinearGradient(
                            colors: [color.opacity(0.3), color.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
        )
        .shadow(color: color.opacity(0.2), radius: 12, x: 0, y: 6)
    }
    
    private func enhancedCategoriesSection() -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "square.grid.2x2.fill")
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.purple, .pink],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .font(.system(size: 16, weight: .bold))
                    .shadow(color: .purple.opacity(0.5), radius: 8, x: 0, y: 4)
                
                Text("Catégories populaires")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Spacer()
            }
            .padding(.horizontal, 20)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(["Action", "Comédie", "Drame", "Science-fiction", "Horreur", "Animation"], id: \.self) { category in
                        enhancedCategoryButton(category: category)
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }
    
    private func enhancedCategoryButton(category: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: getCategoryIcon(category))
                .font(.system(size: 14, weight: .semibold))
            
            Text(category)
                .font(.system(size: 14, weight: .semibold))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.15), Color.white.opacity(0.08)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
            }
        )
        .foregroundColor(.white)
        .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
    }
    
    private func enhancedTrendingSection() -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.orange.opacity(0.4), Color.clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: 20
                            )
                        )
                        .frame(width: 32, height: 32)
                        .blur(radius: 8)
                    
                    Image(systemName: "flame.fill")
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.orange, .red],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .font(.system(size: 16, weight: .bold))
                        .shadow(color: .orange.opacity(0.6), radius: 10, x: 0, y: 4)
                }
                
                Text("Tendances actuelles")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 20)
            
            if viewModel.isTrendingLoading || viewModel.trendingMovies.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(0..<3) { _ in
                            enhancedMovieCardPlaceholder()
                        }
                    }
                    .padding(.horizontal, 20)
                }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(viewModel.trendingMovies, id: \.id) { movie in
                            NavigationLink(destination: MovieDetailView(movie: movie)) {
                                enhancedMovieCard(movie)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
    }
    
    // MARK: - Cartes de films améliorées
    
    private func enhancedMovieCard(_ movie: Movie) -> some View {
        VStack(alignment: .center, spacing: 10) {
            ZStack(alignment: .topTrailing) {
                // Poster avec effet de profondeur
                Group {
                    if let posterUrl = movie.posterUrl, let url = URL(string: posterUrl) {
                        AsyncImage(url: url) { phase in
                            switch phase {
                            case .success(let image):
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            case .empty:
                                ZStack {
                                    LinearGradient(
                                        colors: [Color.gray.opacity(0.3), Color.gray.opacity(0.1)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                    ProgressView()
                                        .tint(.white)
                                }
                            default:
                                ZStack {
                                    LinearGradient(
                                        colors: [Color.gray.opacity(0.3), Color.gray.opacity(0.1)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                    Image(systemName: "photo.fill")
                                        .font(.system(size: 32))
                                        .foregroundColor(.white.opacity(0.3))
                                }
                            }
                        }
                    } else {
                        ZStack {
                            LinearGradient(
                                colors: [Color.gray.opacity(0.3), Color.gray.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            Image(systemName: "film.fill")
                                .font(.system(size: 32))
                                .foregroundColor(.white.opacity(0.3))
                        }
                    }
                }
                .frame(width: 160, height: 240)
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(
                            LinearGradient(
                                colors: [Color.white.opacity(0.3), Color.white.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
                .shadow(color: .black.opacity(0.4), radius: 16, x: 0, y: 8)
                
                // Badge de note amélioré
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.yellow)
                    
                    Text(String(format: "%.1f", movie.rating))
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(Color.black.opacity(0.7))
                        .overlay(
                            Capsule()
                                .stroke(Color.white.opacity(0.2), lineWidth: 1)
                        )
                )
                .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
                .padding(10)
            }
            
            // Informations du film - centrées
            VStack(alignment: .center, spacing: 6) {
                Text(movie.title)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .frame(width: 160)
                
                if !movie.genre.isEmpty {
                    HStack(spacing: 6) {
                        ForEach(movie.genre.prefix(2), id: \.self) { genre in
                            Text(genre)
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(.white.opacity(0.8))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule()
                                        .fill(Color.white.opacity(0.12))
                                        .overlay(
                                            Capsule()
                                                .stroke(Color.white.opacity(0.15), lineWidth: 0.5)
                                        )
                                )
                        }
                    }
                }
                
                if let reason = movie.recommendationReason {
                    Text(reason)
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.6))
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                        .frame(width: 160)
                }
            }
            .frame(width: 160)
        }
    }
    
    private func enhancedMovieCardPlaceholder() -> some View {
        VStack(alignment: .center, spacing: 10) {
            RoundedRectangle(cornerRadius: 18)
                .fill(
                    LinearGradient(
                        colors: [Color.gray.opacity(0.3), Color.gray.opacity(0.15)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 160, height: 240)
                .overlay(
                    Image(systemName: "film")
                        .font(.system(size: 40))
                        .foregroundColor(.white.opacity(0.2))
                )
                .shadow(color: .black.opacity(0.3), radius: 12, x: 0, y: 6)
            
            VStack(alignment: .center, spacing: 6) {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 120, height: 16)
                
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.gray.opacity(0.15))
                    .frame(width: 100, height: 12)
            }
            .frame(width: 160)
        }
    }
    
    // MARK: - Helpers
    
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
}

// MARK: - Composants personnalisés

// Remplacez votre ancienne structure IconFeatureCard par celle-ci

struct EnhancedScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
            .brightness(configuration.isPressed ? -0.05 : 0)
    }
}

// MARK: - Preview

#Preview {
    RecommandationHomeView()
        .preferredColorScheme(.dark)
}
