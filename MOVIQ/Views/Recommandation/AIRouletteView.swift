import SwiftUI

// MARK: - AI Roulette View
// Main screen for AI Roulette Cinematic experience

struct AIRouletteView: View {
    @StateObject private var viewModel = RecommendationViewModel()
    @StateObject private var swipeEngine = SwipeEngine()
    @StateObject private var particleEngine = ParticleEngine()
    
    @State private var movies: [Movie] = []
    @State private var currentIndex: Int = 0
    @State private var showWheelAnimation: Bool = false
    @State private var isWheelSpinning: Bool = false
    @State private var wheelRotation: Double = 0
    @State private var showNoMoreMovies: Bool = false
    @State private var selectedMovie: Movie?
    @State private var showMovieDetail: Bool = false
    
    var currentMovie: Movie? {
        guard currentIndex < movies.count else { return nil }
        return movies[currentIndex]
    }
    
    var body: some View {
        ZStack {
            // MARK: - Background
            AIRouletteDesignTokens.Colors.moviqDark
                .ignoresSafeArea()
            
            // MARK: - Animated Background Gradient
            VStack {
                LinearGradient(
                    gradient: Gradient(colors: [
                        AIRouletteDesignTokens.Colors.moviqPurple.opacity(0.1),
                        AIRouletteDesignTokens.Colors.moviqDark
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
            }
            
            // MARK: - Particle Layer
            ParticleView(engine: particleEngine)
                .ignoresSafeArea()
            
            // MARK: - Main Content
            VStack(spacing: 0) {
                // MARK: - Header
                VStack(spacing: 8) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("AI Roulette")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text("Let AI pick your next favorite")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(AIRouletteDesignTokens.Colors.holoGlow.opacity(0.8))
                        }
                        
                        Spacer()
                        
                        // Info button
                        Button(action: {}) {
                            Image(systemName: "info.circle.fill")
                                .font(.system(size: 20))
                                .foregroundColor(AIRouletteDesignTokens.Colors.neonCyan)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                    .padding(.bottom, 12)
                }
                
                // MARK: - Wheel Section
                if showWheelAnimation && !isWheelSpinning {
                    VStack(spacing: 16) {
                        Text("Spin the wheel")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(AIRouletteDesignTokens.Colors.holoGlow)
                        
                        AIRouletteWheel {
                            onWheelSpinComplete()
                        }
                        .frame(height: 320)
                        .onTapGesture {
                            onWheelSpinComplete()
                        }
                        
                        Text("Tap the wheel to spin")
                            .font(.system(size: 12))
                            .foregroundColor(AIRouletteDesignTokens.Colors.holoGlow.opacity(0.6))
                    }
                    .padding(.vertical, 24)
                    .transition(.opacity.combined(with: .scale))
                } else if !showWheelAnimation && currentMovie != nil {
                    // MARK: - Card Section
                    VStack(spacing: 20) {
                        // Movie Card
                        MovieCard3D(
                            movie: currentMovie!,
                            isActive: true,
                            onDragChanged: { _ in },
                            onDragEnded: { _ in }
                        )
                        .offset(x: swipeEngine.swipeOffset)
                        .rotationEffect(.degrees(swipeEngine.swipeRotation))
                        .opacity(swipeEngine.swipeOpacity)
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    swipeEngine.onDragChanged(value: value)
                                }
                                .onEnded { value in
                                    swipeEngine.onDragEnded(value: value)
                                    
                                    let translation = value.translation.width
                                    let isSwipeComplete = abs(translation) > 100 || abs(value.velocity.width) > 1000
                                    
                                    if isSwipeComplete {
                                        let isLike = translation > 0
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                            onSwipeComplete(isLike: isLike)
                                        }
                                    }
                                }
                        )
                        
                        // Swipe Feedback
                        SwipeFeedbackOverlay(engine: swipeEngine, particleEngine: particleEngine)
                    }
                    .padding(.vertical, 20)
                } else if showNoMoreMovies {
                    // MARK: - No More Movies
                    VStack(spacing: 24) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(AIRouletteDesignTokens.Colors.successGreen)
                        
                        VStack(spacing: 8) {
                            Text("All caught up!")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text("You've reviewed all available movies")
                                .font(.system(size: 14))
                                .foregroundColor(AIRouletteDesignTokens.Colors.holoGlow.opacity(0.7))
                        }
                        
                        Button(action: { resetRoulette() }) {
                            HStack {
                                Image(systemName: "arrow.clockwise")
                                Text("Start Over")
                            }
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        AIRouletteDesignTokens.Colors.neonCyan,
                                        AIRouletteDesignTokens.Colors.neonPurple
                                    ]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(12)
                        }
                    }
                    .padding(24)
                    .frame(maxWidth: .infinity)
                    .background(AIRouletteDesignTokens.Colors.moviqPurple.opacity(0.2))
                    .cornerRadius(16)
                    .padding(24)
                }
                
                Spacer()
                
                // MARK: - Action Buttons
                if !showWheelAnimation && currentMovie != nil && !showNoMoreMovies {
                    HStack(spacing: 16) {
                        // AI Swipe Button
                        Button(action: { performAISwipe() }) {
                            HStack {
                                Image(systemName: "sparkles")
                                Text("AI Swipe")
                            }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(AIRouletteDesignTokens.Colors.neonPurple)
                            .cornerRadius(10)
                        }
                        
                        // Spin Wheel Button
                        Button(action: { showWheelAnimation = true }) {
                            HStack {
                                Image(systemName: "circle.fill")
                                Text("Spin")
                            }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(AIRouletteDesignTokens.Colors.neonCyan)
                            .cornerRadius(10)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                }
            }
        }
        .onAppear {
            loadMovies()
        }
        .navigationDestination(isPresented: $showMovieDetail) {
            if let movie = selectedMovie {
                MovieDetailView(movie: movie)
            }
        }
    }
    
    // MARK: - Methods
    
    private func loadMovies() {
        Task {
            await viewModel.getTrendingMovies()
            await MainActor.run {
                // Use trending movies if available, otherwise use fallback
                if !viewModel.trendingMovies.isEmpty {
                    movies = viewModel.trendingMovies
                } else {
                    // Fallback movies for demo
                    movies = [
                        Movie(id: "1", title: "Inception", genres: ["Sci-Fi", "Action"], releaseDate: "2010-07-16", rating: 8.8),
                        Movie(id: "2", title: "The Matrix", genres: ["Sci-Fi", "Action"], releaseDate: "1999-03-31", rating: 8.7),
                        Movie(id: "3", title: "Interstellar", genres: ["Sci-Fi", "Drama"], releaseDate: "2014-11-07", rating: 8.6),
                        Movie(id: "4", title: "The Dark Knight", genres: ["Action", "Crime"], releaseDate: "2008-07-18", rating: 9.0),
                        Movie(id: "5", title: "Pulp Fiction", genres: ["Crime", "Drama"], releaseDate: "1994-10-14", rating: 8.9)
                    ]
                }
                swipeEngine.reset()
            }
        }
    }
    
    private func onWheelSpinComplete() {
        isWheelSpinning = true
        
        // Simulate AI decision
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            let isLike = Bool.random()
            swipeEngine.performAISwipe(isLike: isLike)
            
            // Wait a bit before starting fade out animation
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                // Animate wheel disappearance (fade out + scale)
                withAnimation(.easeInOut(duration: 0.6)) {
                    showWheelAnimation = false
                }
                
                // Then process the swipe after animation completes
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                    onSwipeComplete(isLike: isLike)
                    isWheelSpinning = false
                }
            }
        }
    }
    
    private func onSwipeComplete(isLike: Bool) {
        if isLike {
            particleEngine.emitConfettiParticles(at: CGPoint(x: UIScreen.main.bounds.midX, y: UIScreen.main.bounds.midY), count: 50)
            HapticManager.shared.likeConfirmed()
        } else {
            particleEngine.emitRejectParticles(at: CGPoint(x: UIScreen.main.bounds.midX, y: UIScreen.main.bounds.midY), count: 20)
        }
        
        // Move to next movie
        currentIndex += 1
        swipeEngine.reset()
        
        if currentIndex >= movies.count {
            showNoMoreMovies = true
        }
    }
    
    private func performAISwipe() {
        let isLike = Bool.random()
        swipeEngine.performAISwipe(isLike: isLike)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            onSwipeComplete(isLike: isLike)
        }
    }
    
    private func resetRoulette() {
        currentIndex = 0
        showNoMoreMovies = false
        showWheelAnimation = false
        swipeEngine.reset()
        loadMovies()
    }
}

// MARK: - Preview

#if DEBUG
struct AIRouletteView_Previews: PreviewProvider {
    static var previews: some View {
        AIRouletteView()
    }
}
#endif
