import SwiftUI
import AVKit

struct RecommandationHomeView: View {
    @StateObject private var viewModel = RecommendationViewModel()
    @State private var showSettingsAlert = false
    @State private var isAppeared = false
    @State private var dailyTrailers: [DailyTrailer] = []
    @State private var isLoadingTrailers = false
    var embeddedInMainView: Bool = false
    
    // Enhanced gradients with more depth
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
            viewModel.getTrendingMovies(timeframe: "week", limit: 20)
            loadDailyTrailers()
            withAnimation(.easeOut(duration: 0.5)) {
                isAppeared = true
            }
        }
    }
    
    private func loadDailyTrailers() {
        isLoadingTrailers = true
        Task {
            do {
                let trailers: [DailyTrailer] = try await APIService.shared.makeRequest(endpoint: "/api/recommendations/trailers/daily?limit=10")
                await MainActor.run {
                    self.dailyTrailers = trailers
                    self.isLoadingTrailers = false
                }
            } catch {
                print("❌ Error loading daily trailers: \(error)")
                await MainActor.run {
                    self.isLoadingTrailers = false
                }
            }
        }
    }
    
    private var contentView: some View {
        VStack(spacing: 0) {
            // Premium header with glassmorphism effect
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
                        Text("Recommendations")
                            .font(.system(size: 30, weight: .black, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.white, .white.opacity(0.9)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .shadow(color: .black.opacity(0.4), radius: 4, x: 0, y: 2)
                        
                        Text("Discover movies tailored to your mood")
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
            
            // Scrollable content
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // "For You" section
                    personalizedSection
                        .padding(.top, 8)
                        .opacity(isAppeared ? 1 : 0)
                        .offset(y: isAppeared ? 0 : 30)
                        .animation(.spring(response: 0.7, dampingFraction: 0.8).delay(0.2), value: isAppeared)

                    
                    
                    
                    VStack(spacing: 8) {
                            // Shine effect line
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
                            
                            // Center icon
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
                    
                    
                    
                    
                    // Features grid with parallax effect
                    let columns = [
                        GridItem(.flexible(), spacing: 16),
                        GridItem(.flexible(), spacing: 16)
                    ]
                    LazyVGrid(columns: columns, spacing: 16) {
                        NavigationLink(destination: SuggestionView()) {
                            IconFeatureCard(
                                systemIcon: "brain.head.profile",
                                title: "Suggestion",
                                subtitle: "Personalized movie",
                                gradient: gradients[0],
                                height: 140
                            )
                        }
                        .buttonStyle(EnhancedScaleButtonStyle())

                        NavigationLink(destination: ChatbotView()) {
                            IconFeatureCard(
                                systemIcon: "bubble.left.and.bubble.right",
                                title: "AI Assistant",
                                subtitle: "Personalized advice",
                                gradient: gradients[1],
                                height: 140
                            )
                        }
                        .buttonStyle(EnhancedScaleButtonStyle())

                        NavigationLink(destination: CineTalkView()) {
                            IconFeatureCard(
                                systemIcon: "theatermasks.fill",
                                title: "Ciné-Talk",
                                subtitle: "Chat with characters",
                                gradient: [Color(hex: "FF416C"), Color(hex: "FF4B2B")],
                                height: 140
                            )
                        }
                        .buttonStyle(EnhancedScaleButtonStyle())

                        NavigationLink(destination: VisionView()) {
                            IconFeatureCard(
                                systemIcon: "camera.viewfinder",
                                title: "Analysis",
                                subtitle: "Image recognition",
                                gradient: gradients[2],
                                height: 140
                            )
                        }
                        .buttonStyle(EnhancedScaleButtonStyle())

                        NavigationLink(destination: StatsView()) {
                            IconFeatureCard(
                                systemIcon: "chart.bar.fill",
                                title: "Statistics",
                                subtitle: "Your trends",
                                gradient: gradients[3],
                                height: 140
                            )
                        }
                        .buttonStyle(EnhancedScaleButtonStyle())
                        
                        NavigationLink(destination: WatchlistView()) {
                            IconFeatureCard(
                                systemIcon: "list.bullet.rectangle",
                                title: "Watchlist",
                                subtitle: "My playlists",
                                gradient: gradients[4],
                                height: 140
                            )
                        }
                        .buttonStyle(EnhancedScaleButtonStyle())
                        
                        NavigationLink(destination: GlobeView()) {
                            IconFeatureCard(
                                systemIcon: "globe",
                                title: "Globe",
                                subtitle: "Explore by country",
                                gradient: [Color(hex: "00CED1"), Color(hex: "1E90FF")],
                                height: 140
                            )
                        }
                        .buttonStyle(EnhancedScaleButtonStyle())
                        
                        NavigationLink(destination: AIRouletteView()) {
                            IconFeatureCard(
                                systemIcon: "circle.fill",
                                title: "AI Roulette",
                                subtitle: "Holographic wheel",
                                gradient: [Color(hex: "00FFFF"), Color(hex: "CC00FF")],
                                height: 140
                            )
                        }
                        .buttonStyle(EnhancedScaleButtonStyle())
                        
                        NavigationLink(destination: RouletteEntryView()) {
                            IconFeatureCard(
                                systemIcon: "die.face.5.fill",
                                title: "Roulette",
                                subtitle: "Swipe & discover",
                                gradient: [Color(hex: "6B4CE5"), Color(hex: "1a1a2e")],
                                height: 140
                            )
                        }
                        .buttonStyle(EnhancedScaleButtonStyle())
                        
                        NavigationLink(destination: CineEarView()) {
                            IconFeatureCard(
                                systemIcon: "waveform.circle.fill",
                                title: "CineEar",
                                subtitle: "Audio Analysis",
                                gradient: [Color(hex: "8E2DE2"), Color(hex: "4A00E0")],
                                height: 140
                            )
                        }
                        .buttonStyle(EnhancedScaleButtonStyle())
                        
                        NavigationLink(destination: AdvancedSearchView()) {
                            IconFeatureCard(
                                systemIcon: "magnifyingglass",
                                title: "Recherche",
                                subtitle: "Recherche avancée",
                                gradient: [Color(hex: "6B4CE5"), Color(hex: "9C27B0")],
                                height: 140
                            )
                        }
                        .buttonStyle(EnhancedScaleButtonStyle())
                        
                        NavigationLink(destination: FollowedActorsAndRumorsView()) {
                            IconFeatureCard(
                                systemIcon: "person.2.fill",
                                title: "Followed Actors",
                                subtitle: "Mes acteurs suivis",
                                gradient: [Color(hex: "4DABF7"), Color(hex: "2196F3")],
                                height: 140
                            )
                        }
                        .buttonStyle(EnhancedScaleButtonStyle())
                    }
                    .padding(.horizontal, 20)
                    .opacity(isAppeared ? 1 : 0)
                    .offset(y: isAppeared ? 0 : 30)
                    .animation(.spring(response: 0.7, dampingFraction: 0.8).delay(0.3), value: isAppeared)
                    
                    // Statistics with modern design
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
                    
                    // Categories with improved design
                    enhancedCategoriesSection()
                        .padding(.top, 12)
                        .opacity(isAppeared ? 1 : 0)
                        .offset(y: isAppeared ? 0 : 30)
                        .animation(.spring(response: 0.7, dampingFraction: 0.8).delay(0.4), value: isAppeared)
                    
                    // Trends with premium design
                    enhancedTrendingSection()
                        .padding(.top, 16)
                        .opacity(isAppeared ? 1 : 0)
                        .offset(y: isAppeared ? 0 : 30)
                        .animation(.spring(response: 0.7, dampingFraction: 0.8).delay(0.5), value: isAppeared)
                    
                    // Daily Trailers Section
                    dailyTrailersSection()
                        .padding(.top, 16)
                        .opacity(isAppeared ? 1 : 0)
                        .offset(y: isAppeared ? 0 : 30)
                        .animation(Animation.spring(response: 0.7, dampingFraction: 0.8).delay(0.55), value: isAppeared)
                    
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
    
    // MARK: - Enhanced Sections
    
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
                
                Text("For You")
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
                
                Text("Your Statistics")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 20)
            
            HStack(spacing: 14) {
                enhancedStatCard(
                    icon: "film.fill",
                    label: "Movies",
                    value: "\(stats.totalMoviesWatched)",
                    color: .blue,
                    accentColor: .cyan
                )
                enhancedStatCard(
                    icon: "star.fill",
                    label: "Average",
                    value: String(format: "%.1f", stats.averageRating),
                    color: .yellow,
                    accentColor: .orange
                )
                enhancedStatCard(
                    icon: "flame.fill",
                    label: "Streak",
                    value: "\(stats.streakDays)d",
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
                
                Text("Your Statistics")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 20)
            
            HStack(spacing: 14) {
                enhancedStatCard(icon: "film.fill", label: "Movies", value: "0", color: .blue, accentColor: .cyan)
                enhancedStatCard(icon: "star.fill", label: "Average", value: "0.0", color: .yellow, accentColor: .orange)
                enhancedStatCard(icon: "flame.fill", label: "Streak", value: "0d", color: .orange, accentColor: .red)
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
                
                Text("Popular Categories")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Spacer()
            }
            .padding(.horizontal, 20)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(["Action", "Comedy", "Drama", "Science Fiction", "Horror", "Animation"], id: \.self) { category in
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
                
                Text("Current Trends")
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
    
    // MARK: - Enhanced Movie Cards
    
    private func enhancedMovieCard(_ movie: Movie) -> some View {
        VStack(alignment: .center, spacing: 10) {
            ZStack(alignment: .topTrailing) {
                // Poster with depth effect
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
                
                // Enhanced rating badge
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
            
            // Movie information - centered
            VStack(alignment: .center, spacing: 6) {
            Text(movie.title)
                .font(.headline)
                .foregroundColor(.white)
                .lineLimit(2)              // ⬅️ empêche le texte de dépasser
                .frame(height: 40)         // ⬅️ fixe la hauteur pour aligner les films

                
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
        case "comedy":
            return "face.smiling"
        case "drama":
            return "heart.fill"
        case "science fiction":
            return "sparkles"
        case "horror":
            return "eye.fill"
        case "animation":
            return "star.fill"
        default:
            return "film"
        }
    }
    
    // MARK: - Daily Trailers Section
    private func dailyTrailersSection() -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.red, .orange],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                Text("Bande-annonces du jour")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Spacer()
            }
            .padding(.horizontal, 20)
            
            if isLoadingTrailers || dailyTrailers.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(0..<3) { _ in
                            trailerCardPlaceholder()
                        }
                    }
                    .padding(.horizontal, 20)
                }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(dailyTrailers) { trailer in
                            NavigationLink(destination: MovieDetailView(movie: Movie(
                                id: trailer.movieId,
                                title: trailer.movieTitle,
                                overview: nil,
                                genres: [],
                                duration: nil,
                                releaseDate: trailer.movieReleaseDate,
                                posterPath: trailer.moviePoster,
                                backdropPath: trailer.movieBackdrop,
                                rating: trailer.movieRating
                            ))) {
                                trailerCard(trailer: trailer)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
    }
    
    private func trailerCard(trailer: DailyTrailer) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .bottomLeading) {
                if let thumbnailUrl = URL(string: trailer.trailerThumbnail) {
                    AsyncImage(url: thumbnailUrl) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(width: 280, height: 160)
                                .clipped()
                        default:
                            Rectangle()
                                .fill(Color.gray.opacity(0.3))
                                .frame(width: 280, height: 160)
                        }
                    }
                } else {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 280, height: 160)
                }
                
                Rectangle()
                    .fill(Color.black.opacity(0.3))
                    .frame(width: 280, height: 160)
                
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 48))
                    .foregroundColor(.white)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(trailer.movieTitle)
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .lineLimit(1)
                    Text(trailer.trailerName)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.white.opacity(0.8))
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.clear, Color.black.opacity(0.8)]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }
            .cornerRadius(12)
        }
    }
    
    private func trailerCardPlaceholder() -> some View {
        Rectangle()
            .fill(Color.gray.opacity(0.3))
            .frame(width: 280, height: 160)
            .cornerRadius(12)
            .overlay(
                ProgressView()
                    .tint(.white.opacity(0.5))
            )
    }
}

// MARK: - Custom Components

// Replace your old IconFeatureCard structure with this one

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
