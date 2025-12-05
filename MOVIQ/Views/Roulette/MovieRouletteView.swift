import SwiftUI

// MARK: - MovieRouletteView

struct MovieRouletteView: View {
    @StateObject private var viewModel = RouletteViewModel()
    @Environment(\.dismiss) var dismiss
    @State private var showDetails = false
    @State private var selectedMovie: Movie?
    @State private var showSummary = false
    @State private var showPreferences = false
    @State private var showSurpriseBox = false
    @State private var lastSurpriseBoxShown = 0
    
    // State to track if we just swiped (to display AI animation)
    @State private var isSwiping = false
    @State private var lastSwipeAction: SwipeAction? = nil
    
    // MARK: - View Components
    
    /// Premium cinema background, dark, with subtle projector halo
    private var backgroundView: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(hex: "05010B"),
                    Color(hex: "090013"),
                    Color(hex: "14021E")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            RadialGradient(
                colors: [
                    Color.white.opacity(0.20),
                    Color.clear
                ],
                center: .init(x: 0.5, y: 0.12),
                startRadius: 0,
                endRadius: 450
            )
            .blendMode(.softLight)
            .ignoresSafeArea()
        }
    }
    
    /// AI banner like on Android (cinema), iOS version
    private var aiHeader: some View {
        let hasInsights = viewModel.preferenceInsights != nil
        let label: String = {
            if hasInsights && viewModel.totalSwipes >= 20 {
                return "Personalized cinephile profile activated"
            } else if viewModel.totalSwipes >= 5 {
                return "MOVIQ is learning your movie style"
            } else {
                return "Start swiping to train MOVIQ"
            }
        }()
        
        return HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: "FFD700").opacity(0.22),
                                Color(hex: "FFB300").opacity(0.10)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 30, height: 30)
                
                Image(systemName: "star.fill")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(hex: "FFD700"))
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text("MOVIQ · Cinema AI Assistant")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.white)
                
                Text(label)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
                    .lineLimit(1)
            }
            
            Spacer()
            
            Text("\(viewModel.totalSwipes) swipes")
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(Color(hex: "FFD700").opacity(0.9))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .background(
            RoundedRectangle(cornerRadius: 999)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 999)
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.20),
                                    Color.white.opacity(0.05)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        )
        .padding(.horizontal, 20)
        .padding(.top, 20)
    }
    
    private var mainContent: some View {
        VStack(spacing: 0) {
            aiHeader
            
            if viewModel.totalSwipes > 0 {
                progressBarView
            } else {
                Spacer().frame(height: 12)
            }
            
            cardsZone
                .frame(maxWidth: .infinity)
                .frame(maxHeight: .infinity)
                .zIndex(1)
                .clipped()
            
            Spacer()
        }
    }
    
    /// Cinema progress bar (gold + purple)
    private var progressBarView: some View {
        VStack(spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Cinema profile in progress")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.white.opacity(0.95))
                    Text("The more you swipe, the better the recommendations.")
                        .font(.system(size: 9, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                }
                Spacer()
                Text("\(Int(viewModel.getProgressPercentage() * 100))%")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color(hex: "FFD700"))
            }
            .padding(.horizontal, 14)
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 999)
                        .fill(Color.white.opacity(0.12))
                        .frame(height: 6)
                    
                    RoundedRectangle(cornerRadius: 999)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(hex: "FFD700"),
                                    Color(hex: "FF9800")
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(
                            width: geometry.size.width * viewModel.getProgressPercentage(),
                            height: 6
                        )
                        .animation(
                            .spring(response: 0.35, dampingFraction: 0.85),
                            value: viewModel.getProgressPercentage()
                        )
                }
            }
            .frame(height: 6)
            .padding(.horizontal, 14)
        }
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.18),
                                    Color.white.opacity(0.05)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
                .shadow(color: .black.opacity(0.28), radius: 12, x: 0, y: 8)
        )
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .zIndex(100)
    }
    
    private var cardsZone: some View {
        ZStack {
            if isSwiping {
                // Display AI animation after a swipe
                AILoadingAnimation(swipeAction: lastSwipeAction)
                    .onChange(of: viewModel.isLoading) { isLoading in
                        // Reset when loading is complete
                        if !isLoading {
                            if viewModel.currentMovie != nil || viewModel.showCooldown {
                                isSwiping = false
                                lastSwipeAction = nil
                            }
                        }
                    }
                    .onChange(of: viewModel.showCooldown) { showCooldown in
                        if showCooldown {
                            isSwiping = false
                            lastSwipeAction = nil
                        }
                    }
                    .onChange(of: viewModel.currentMovie?.id) { _ in
                        // Reset when a new movie is loaded
                        if viewModel.currentMovie != nil {
                            isSwiping = false
                            lastSwipeAction = nil
                        }
                    }
            } else if viewModel.showCooldown {
                cooldownView
            } else if viewModel.isLoading {
                loadingView
            } else if let errorMessage = viewModel.errorMessage, viewModel.currentMovie == nil {
                errorView(errorMessage)
            } else if let movie = viewModel.currentMovie {
                movieCardsView(movie: movie)
            } else {
                Text("No movies available")
                    .foregroundColor(.white)
                    .font(.system(size: 16, weight: .medium))
            }
        }
        .padding(.top, 10)
    }
    
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .tint(Color(hex: "FFD700"))
                .scaleEffect(1.2)
            
            Text("MOVIQ is analyzing movies for you...")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .padding(.top, 20)
    }
    
    private var cooldownView: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .fill(Color(hex: "FFD700").opacity(0.2))
                    .frame(width: 100, height: 100)
                
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 50))
                    .foregroundColor(Color(hex: "FFD700"))
            }
            .padding(.top, 20)
            
            VStack(spacing: 8) {
                Text("Analyse terminée !")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Vous avez swipé 20 films.\nMOVIQ a analysé vos préférences.")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            if let info = viewModel.cooldownInfo {
               VStack(spacing: 12) {
                   Text("Prochaine session dans")
                       .font(.system(size: 14, weight: .medium))
                       .foregroundColor(.white.opacity(0.6))
                       
                   HStack(spacing: 16) {
                       TimeUnitView(value: info.hours, unit: "H")
                       TimeUnitView(value: info.minutes, unit: "MIN")
                       TimeUnitView(value: info.seconds, unit: "SEC")
                   }
               }
               .padding(.top, 10)
            }
            
            Button(action: {
                showPreferences = true
            }) {
                Text("Voir mon profil ciné")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.black)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 16)
                    .background(Color(hex: "FFD700"))
                    .cornerRadius(16)
            }
            .padding(.top, 20)
            
            Button(action: {
                Task {
                    if viewModel.aiRecommendations.isEmpty {
                        await viewModel.loadAIRecommendations(limit: 18)
                    }
                    showSurpriseBox = true
                }
            }) {
                HStack {
                    Image(systemName: "film.stack.fill")
                    Text("Voir mes suggestions")
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 32)
                .padding(.vertical, 16)
                .background(Color.white.opacity(0.15))
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                )
            }
            
            Button(action: {
                dismiss()
            }) {
                Text("Revenir plus tard")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
            }
        }
        .padding(32)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        )
        .padding(.horizontal, 24)
    }
    
    private func errorView(_ errorMessage: String) -> some View {
        VStack(spacing: 20) {
            Image(systemName: "film.fill")
                .font(.system(size: 60))
                .foregroundColor(Color(hex: "FFD700").opacity(0.8))
            
            Text(errorMessage)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            Text("MOVIQ has no more suggestions based on your current filters.\nTry again later or modify your criteria.")
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            HStack(spacing: 12) {
            Button(action: {
                Task {
                    // Reset swipes in database
                    await viewModel.resetSwipes()
                    // Close the roulette
                    dismiss()
                }
            }) {
                Text("Back")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Color(hex: "6B4CE5"))
                    .cornerRadius(14)
            }
                
                Button(action: {
                    Task {
                        await viewModel.resetSwipes()
                    }
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 14, weight: .semibold))
                        Text("Reset")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Color(hex: "FF6B6B"))
                    .cornerRadius(14)
                }
            }
            .padding(.horizontal, 32)
            .padding(.top, 10)
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                )
        )
        .padding(.horizontal, 32)
    }
    
    private func movieCardsView(movie: Movie) -> some View {
        Group {
            if let nextMovie = viewModel.nextMovie {
                nextCardView(nextMovie: nextMovie)
            }
            mainCardView(movie: movie)
        }
    }
    
    private func nextCardView(nextMovie: Movie) -> some View {
        ElegantMovieCard(
            movie: nextMovie,
            isActive: false,
            blindMode: viewModel.blindMode,
            preferenceInsights: viewModel.preferenceInsights
        )
        .frame(width: 340)
        .scaleEffect(0.95 - min(abs(viewModel.swipeOffset.width) / 2000.0, 0.05))
        .opacity(0.4 + min(abs(viewModel.swipeOffset.width) / 1000.0, 0.3))
        .offset(y: 22 - min(abs(viewModel.swipeOffset.width) / 24.0, 20))
        .animation(.interactiveSpring(response: 0.3, dampingFraction: 0.8), value: viewModel.swipeOffset)
    }
    
    private func mainCardView(movie: Movie) -> some View {
        ElegantMovieCard(
            movie: movie,
            isActive: true,
            blindMode: viewModel.blindMode,
            preferenceInsights: viewModel.preferenceInsights
        )
        .frame(width: 340)
        .offset(viewModel.swipeOffset)
        .rotationEffect(.degrees(viewModel.rotationAngle))
        .scaleEffect(1.0 - min(abs(viewModel.swipeOffset.width) / 1000.0, 0.08))
        .opacity(1.0 - min(abs(viewModel.swipeOffset.width) / 500.0, 0.25))
        .animation(.interactiveSpring(response: 0.25, dampingFraction: 0.8, blendDuration: 0.1), value: viewModel.swipeOffset)
        .animation(.interactiveSpring(response: 0.25, dampingFraction: 0.8, blendDuration: 0.1), value: viewModel.rotationAngle)
        .gesture(mainCardGesture(movie: movie))
        .overlay(swipeBadgeOverlay)
        .onTapGesture {
            selectedMovie = movie
            showDetails = true
        }
        .padding(.top, 16)  // Décale légèrement la card vers le bas
    }
    
    private func mainCardGesture(movie: Movie) -> some Gesture {
        DragGesture(minimumDistance: 5)
            .onChanged { value in
                if viewModel.currentMovie?.id == movie.id {
                    viewModel.updateDragGesture(value)
                }
            }
            .onEnded { value in
                if viewModel.currentMovie?.id == movie.id {
                    // Déterminer l'action basée sur le swipe
                    let threshold: CGFloat = 100
                    if value.translation.width > threshold {
                        isSwiping = true
                        lastSwipeAction = .like
                    } else if value.translation.width < -threshold {
                        isSwiping = true
                        lastSwipeAction = .dislike
                    } else if value.translation.height < -threshold {
                        isSwiping = true
                        lastSwipeAction = .saveForLater
                    }
                    viewModel.handleSwipeEnd(value, movie: movie)
                } else {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        viewModel.swipeOffset = .zero
                        viewModel.rotationAngle = 0
                    }
                }
            }
    }
    
    /// Badge swipe façon cinema (LIKE / NOPE)
    private var swipeBadgeOverlay: some View {
        Group {
            if abs(viewModel.swipeOffset.width) > 50 {
                ZStack {
                    RoundedRectangle(cornerRadius: 18)
                        .fill(
                            LinearGradient(
                                colors: viewModel.swipeOffset.width > 0
                                ? [Color(hex: "2E7D32").opacity(0.96),
                                   Color(hex: "66BB6A").opacity(0.92)]
                                : [Color(hex: "B71C1C").opacity(0.96),
                                   Color(hex: "EF5350").opacity(0.92)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 18)
                                .stroke(Color.white.opacity(0.5), lineWidth: 1)
                        )
                        .shadow(color: .black.opacity(0.4), radius: 14, x: 0, y: 8)
                    
                    Text(viewModel.swipeOffset.width > 0 ? "J'AIME ❤️" : "PAS POUR MOI 👎")
                        .font(.system(size: 22, weight: .heavy))
                        .foregroundColor(.white)
                }
                .frame(width: 160, height: 56)
                .offset(x: viewModel.swipeOffset.width > 0 ? 80 : -80, y: -180)
                .scaleEffect(min(1.0, abs(viewModel.swipeOffset.width) / 200.0))
                .opacity(min(1.0, abs(viewModel.swipeOffset.width) / 90.0))
                .animation(.interactiveSpring(response: 0.2, dampingFraction: 0.85), value: viewModel.swipeOffset.width)
            }
        }
    }
    
    // Boutons flottants en haut à droite
    private var topButtons: some View {
        VStack {
            HStack {
                Spacer()
                VStack(spacing: 12) {
                    FloatingLiquidButton(
                        icon: "chevron.left",
                        color: Color.black.opacity(0.6),
                        action: {
                            dismiss()
                        }
                    )
                    
                    if viewModel.sessionStats.totalSwipes > 0 {
                        FloatingLiquidButton(
                            icon: "chart.bar.fill",
                            color: Color(hex: "6B4CE5").opacity(0.38),
                            action: { showSummary = true }
                        )
                    }
                    
                    FloatingLiquidButton(
                        icon: viewModel.blindMode ? "eye.fill" : "eye.slash.fill",
                        color: Color.black.opacity(0.65),
                        action: { viewModel.toggleBlindMode() }
                    )
                    
                    if viewModel.totalSwipes >= 20 {
                        FloatingLiquidButton(
                            icon: "brain.head.profile",
                            color: (viewModel.preferenceInsights != nil ? Color(hex: "FFD700") : Color.black)
                                .opacity(0.7),
                            action: {
                                showPreferences = true
                                Task {
                                    if viewModel.preferenceInsights == nil && !viewModel.isLoadingInsights {
                                        await viewModel.loadPreferenceInsights()
                                        if viewModel.preferenceInsights == nil {
                                            await viewModel.analyzePreferences()
                                        }
                                    }
                                }
                            }
                        )
                    }
                }
                .padding(.top, 70)
                .padding(.trailing, 20)
            }
            Spacer()
        }
        .zIndex(1000)
        .allowsHitTesting(true)
    }
    
    // Boutons flottants en bas
    private var bottomButtons: some View {
        VStack {
            Spacer()
            
            // Ne afficher les boutons que si l'utilisateur peut encore swiper
            if viewModel.dailyLimitStatus?.canSpin != false {
                HStack(spacing: 34) {
                    FloatingLiquidButton(
                        icon: "xmark",
                        color: Color(hex: "B71C1C").opacity(0.9),
                        action: {
                            isSwiping = true
                            lastSwipeAction = .dislike
                            viewModel.swipeMovieWithAnimation(action: .dislike)
                        }
                    )
                    
                    FloatingLiquidButton(
                        icon: "info.circle.fill",
                        color: Color.black.opacity(0.75),
                        action: {
                            if let movie = viewModel.currentMovie {
                                selectedMovie = movie
                                showDetails = true
                            }
                        }
                    )
                    
                    FloatingLiquidButton(
                        icon: "heart.fill",
                        color: Color(hex: "2E7D32").opacity(0.9),
                        action: {
                            isSwiping = true
                            lastSwipeAction = .like
                            viewModel.swipeMovieWithAnimation(action: .like)
                        }
                    )
                }
                .padding(.bottom, 42)
                .padding(.horizontal, 24)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .zIndex(1000)
        .allowsHitTesting(true)
    }
    
    // MARK: - Body
    
    var body: some View {
        ZStack {
            backgroundView
            mainContent
            if !viewModel.showCooldown {
                topButtons
                bottomButtons
            }
        }
        .task {
            // Charger le statut de limite quotidienne d'abord
            await viewModel.loadDailyLimitStatus()
            
            // Charger le film seulement si la limite n'est pas atteinte
            if viewModel.dailyLimitStatus?.canSpin != false {
                await viewModel.loadNextMovie()
            }
        }
        .sheet(isPresented: $showDetails) {
            if let movie = selectedMovie {
                MovieDetailPlaceholderView(movie: movie)
            }
        }
        .sheet(isPresented: $showSummary) {
            CinemaSummarySheet(stats: viewModel.sessionStats,
                               totalSwipes: viewModel.totalSwipes)
        }
        .sheet(isPresented: $showPreferences) {
            CinemaPreferenceSheet(
                insights: viewModel.preferenceInsights,
                isLoading: viewModel.isLoadingInsights,
                totalSwipes: viewModel.totalSwipes
            )
        }
        .onChange(of: viewModel.totalSwipes) { newValue in
            // Charger les insights si nécessaire
            if newValue >= 20 && viewModel.preferenceInsights == nil && !viewModel.isLoadingInsights {
                Task {
                    await viewModel.loadPreferenceInsights()
                }
            }
            
            // Surprise Box tous les 10 swipes
            if newValue > 0 && newValue >= 20 && newValue > lastSurpriseBoxShown {
                if newValue % 20 == 0 {
                    lastSurpriseBoxShown = newValue
                    // Charger les insights et recommandations
                    Task {
                        if viewModel.preferenceInsights == nil {
                            await viewModel.loadPreferenceInsights()
                        }
                        await viewModel.loadAIRecommendations(limit: 18) // Augmenter à 8 films pour avoir plus de variété
                        try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 secondes
                        showSurpriseBox = true
                    }
                }
            }
        }
        .overlay {
            if showSurpriseBox {
                PopCornSurpriseBox(
                    preferenceInsights: viewModel.preferenceInsights,
                    recommendedMovies: viewModel.isLoadingRecommendations ? [] : viewModel.aiRecommendations,
                    onDismiss: {
                        showSurpriseBox = false
                    },
                    onAddToWatchlist: { movie in
                        Task {
                            await viewModel.addMovieToWatchlist(movieId: movie.id, movieTitle: movie.title)
                        }
                    }
                )
            }
        }
        .overlay(alignment: .top) {
            if let message = viewModel.watchlistMessage {
                // Extraire le titre du film du message
                let title = message.replacingOccurrences(of: "✅ ", with: "")
                    .replacingOccurrences(of: " ajouté à 'Ma Watchlist'", with: "")
                WatchlistSuccessNotification(movieTitle: title) {
                    viewModel.clearWatchlistMessage()
                }
            }
        }
    }
}

// MARK: - Watchlist Success Notification

struct WatchlistSuccessNotification: View {
    let movieTitle: String
    let onDismiss: () -> Void
    @State private var isVisible = false
    @State private var iconRotation: Double = 0
    @State private var checkmarkScale: CGFloat = 0
    
    var body: some View {
        HStack(spacing: 12) {
            // Icône animée
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(hex: "FFC107").opacity(0.3),
                                Color(hex: "FFC107").opacity(0.1)
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 24
                        )
                    )
                    .frame(width: 48, height: 48)
                
                Image(systemName: "bookmark.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(Color(hex: "FFC107"))
                    .rotationEffect(.degrees(iconRotation))
            }
            
            // Message
            VStack(alignment: .leading, spacing: 4) {
                Text("Ajouté à Ma Watchlist")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.white)
                
                Text(movieTitle)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Color(hex: "FFC107"))
                    .lineLimit(1)
            }
            
            Spacer()
            
            // Checkmark animé
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(Color(hex: "4CAF50"))
                .scaleEffect(checkmarkScale)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(hex: "1A1A2E"))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color(hex: "FFC107").opacity(0.6),
                                    Color(hex: "6B4CE5").opacity(0.4)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            ),
                            lineWidth: 1.5
                        )
                )
                .shadow(color: Color(hex: "FFC107").opacity(0.3), radius: 20, x: 0, y: 8)
        )
        .padding(.horizontal, 20)
        .padding(.top, 100)
        .opacity(isVisible ? 1 : 0)
        .offset(y: isVisible ? 0 : -50)
        .scaleEffect(isVisible ? 1 : 0.8)
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                isVisible = true
            }
            
            // Animation de rotation de l'icône
            withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) {
                iconRotation = 360
            }
            
            // Animation du checkmark
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) {
                    checkmarkScale = 1
                }
            }
            
            // Auto-dismiss après 3 secondes
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    isVisible = false
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    onDismiss()
                }
            }
        }
    }
}

// MARK: - Elegant Movie Card (cinéma premium)

struct ElegantMovieCard: View {
    let movie: Movie
    let isActive: Bool
    let blindMode: Bool
    let preferenceInsights: PreferenceInsights?
    
    @State private var isTitleRevealed = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Poster
            ZStack(alignment: .topLeading) {
                Group {
                    AsyncImage(url: URL(string: movie.posterUrl ?? "")) { phase in
                        switch phase {
                        case .empty:
                            Rectangle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color.gray.opacity(0.3),
                                                 Color.gray.opacity(0.1)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .overlay(
                                    ProgressView()
                                        .tint(.white)
                                )
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        case .failure:
                            Rectangle()
                                .fill(Color.gray.opacity(0.3))
                                .overlay(
                                    Image(systemName: "photo.fill")
                                        .foregroundColor(.white.opacity(0.5))
                                        .font(.system(size: 40))
                                )
                        @unknown default:
                            EmptyView()
                        }
                    }
                }
                .frame(width: 340, height: 380)  // exemple

                .clipped()
                
                // Bordure subtile
                RoundedRectangle(cornerRadius: 24)
                    .stroke(Color.white.opacity(0.22), lineWidth: 1)
                    .frame(width: 340, height: 380)  // exemple

                    .blendMode(.screen)
                
                // Tags émotionnels
                VStack(alignment: .leading, spacing: 6) {
                    Spacer().frame(height: 16)
                    HStack(spacing: 8) {
                        ForEach(getEmotionalTags(movie: movie, insights: preferenceInsights).prefix(3), id: \.self) { tag in
                            Text(tag)
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(
                                    LinearGradient(
                                        colors: [
                                            Color(hex: "6B4CE5").opacity(0.9),
                                            Color(hex: "8B6CE5").opacity(0.9)
                                        ],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(999)
                                .shadow(color: .black.opacity(0.35), radius: 4, x: 0, y: 2)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    Spacer()
                }
                .frame(width: 340, height: 380)  // exemple

                .allowsHitTesting(false)
                
                // Badge rating / AI Match en haut à droite
                HStack(spacing: 10) {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .foregroundColor(Color(hex: "FFD700"))
                            .font(.system(size: 12))
                        Text(String(format: "%.1f", movie.rating))
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    
                    let aiScore = getAiMatchScore(movie: movie, insights: preferenceInsights)
                    Text("\(aiScore)%")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(Color(hex: "FFD700"))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 999)
                        .fill(Color.black.opacity(0.65))
                        .overlay(
                            RoundedRectangle(cornerRadius: 999)
                                .stroke(Color.white.opacity(0.25), lineWidth: 1)
                        )
                )
                .padding(.top, 14)
                .padding(.trailing, 14)
                .frame(maxWidth: .infinity, alignment: .topTrailing)
            }
            .frame(width: 340, height: 380)  // exemple
            .cornerRadius(24, corners: [.topLeft, .topRight])
            .clipped()
            
            // Infos
            VStack(alignment: .leading, spacing: 10) {
                Text(generateHookPhrase(movie: movie, insights: preferenceInsights))
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color(hex: "FFD700"))
                    .lineLimit(2)
                    .padding(.bottom, 2)
                
                if blindMode && !isTitleRevealed {
                    HStack(spacing: 8) {
                        Text("???")
                            .font(.system(size: 24, weight: .heavy))
                            .foregroundColor(.white)
                            .onTapGesture {
                                withAnimation(.spring()) {
                                    isTitleRevealed = true
                                }
                            }
                        Text("(toucher pour révéler)")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.white.opacity(0.6))
                    }
                } else {
                    Text(movie.title)
                        .font(.system(size: 24, weight: .heavy))
                        .foregroundColor(.white)
                        .lineLimit(2)
                }
                
                HStack(alignment: .center, spacing: 10) {
                    HStack(spacing: 6) {
                        ForEach(movie.genres.prefix(2), id: \.self) { genre in
                            Text(genre)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(.white.opacity(0.9))
                                .padding(.horizontal, 9)
                                .padding(.vertical, 4)
                                .background(Color.white.opacity(0.12))
                                .cornerRadius(8)
                        }
                    }
                    
                    Spacer()
                    
                    if let duration = movie.duration {
                        Text("\(duration) min")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                
                Text(movie.overview)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.85))
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
                
                Text("Sélection affinée en temps réel par MOVIQ.")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
                    .padding(.top, 2)
            }
            .padding(18)
            .frame(width: 340)
            .background(
                LinearGradient(
                    colors: [
                        Color(hex: "07040E").opacity(0.98),
                        Color(hex: "12001C").opacity(0.98)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .cornerRadius(24, corners: [.bottomLeft, .bottomRight])
        }
        .frame(width: 340)
        .shadow(color: .black.opacity(isActive ? 0.5 : 0.3), radius: isActive ? 22 : 14, x: 0, y: isActive ? 14 : 8)
        .onChange(of: blindMode) { newValue in
            isTitleRevealed = !newValue
        }
    }
}

// MARK: - AI Match Score (same logique que Android)

func getAiMatchScore(movie: Movie, insights: PreferenceInsights? = nil) -> Int {
    var base = min(max(movie.rating * 10, 0.0), 95.0)
    if let insights = insights {
        let matchesPreferredGenres = movie.genres.contains { genre in
            insights.preferredGenres.contains { $0.lowercased() == genre.lowercased() }
        }
        if matchesPreferredGenres { base += 5 }
    }
    return Int(base).clamped(to: 40...99)
}

extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}

// MARK: - Summary Sheet Cinéma (NOUVELLE VERSION)

struct CinemaSummarySheet: View {
    let stats: SessionStats
    let totalSwipes: Int
    @Environment(\.dismiss) var dismiss
    @State private var showConfetti = false
    @State private var iconScale: CGFloat = 0.5
    @State private var titleAlpha: Double = 0
    
    var body: some View {
        NavigationView {
            ZStack {
                // Fond cinéma premium
                LinearGradient(
                    colors: [
                        Color(hex: "05010B"),
                        Color(hex: "090013"),
                        Color(hex: "14021E")
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                // Confettis
                if showConfetti {
                    ConfettiAnimation()
                }
                
                VStack(spacing: 24) {
                    // Bandeau IA
                    HStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(hex: "FFD700").opacity(0.22),
                                            Color(hex: "FFB300").opacity(0.10)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 30, height: 30)
                            
                            Image(systemName: "sparkles")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(Color(hex: "FFD700"))
                        }
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("MOVIQ · Récap de session")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white)
                            Text("Analyse de vos derniers swipes cinéma")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(.white.opacity(0.7))
                        }
                        
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 24) {
                            // Icône animée
                            Text("🎬")
                                .font(.system(size: 64))
                                .scaleEffect(iconScale)
                            
                            // Titre animé
                            Text("Session Summary")
                                .font(.system(size: 30, weight: .bold))
                                .foregroundColor(.white)
                                .opacity(titleAlpha)
                                .padding(.top, 8)
                            
                            CinemaTicketSummary(stats: stats, totalSwipes: totalSwipes)
                                .padding(.horizontal, 20)
                            
                            if stats.likes > 0 {
                                CinemaAwardBadge(text: badgeText(for: stats))
                                    .padding(.horizontal, 20)
                            }
                            
                            if !stats.preferredGenres.isEmpty {
                                Text("L’IA a repéré un nouveau genre favori : \(stats.preferredGenres.first ?? "")")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(.white.opacity(0.8))
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 32)
                            }
                            
                            Spacer(minLength: 24)
                        }
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
            .onAppear {
                // Démarrer les animations
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    showConfetti = true
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) {
                        iconScale = 1.0
                    }
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    withAnimation(.easeIn(duration: 0.5)) {
                        titleAlpha = 1.0
                    }
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    showConfetti = false
                }
            }
        }
    }
    
    private func badgeText(for stats: SessionStats) -> String {
        switch stats.likes {
        case 0..<5:
            return "Explorateur discret"
        case 5..<15:
            return "Cinéphile en progression"
        case 15..<30:
            return "Swipe Master"
        default:
            return "Ultra Cinéphile MOVIQ"
        }
    }
}

// Ticket cinéma avec stats
struct CinemaTicketSummary: View {
    let stats: SessionStats
    let totalSwipes: Int
    
    var body: some View {
        ZStack {
            // Ticket background
            RoundedRectangle(cornerRadius: 26)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(hex: "160018"),
                            Color(hex: "220028"),
                            Color(hex: "160018")
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: .black.opacity(0.35), radius: 18, x: 0, y: 10)
                .overlay(
                    RoundedRectangle(cornerRadius: 26)
                        .stroke(Color.white.opacity(0.18), lineWidth: 1)
                )
            
            VStack(spacing: 16) {
                HStack {
                    Text("MOVIQ • CINÉMA")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white.opacity(0.8))
                    Spacer()
                    Text("SESSION PASS")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Color(hex: "FFD700"))
                }
                
                Divider().background(Color.white.opacity(0.25))
                
                VStack(spacing: 12) {
                    summaryRow(
                        icon: "heart.fill",
                        color: .green,
                        title: "Liked",
                        value: "\(stats.likes)"
                    )
                    
                    summaryRow(
                        icon: "xmark.circle.fill",
                        color: .red,
                        title: "Disliked",
                        value: "\(stats.dislikes)"
                    )
                    
                    if stats.saved > 0 {
                        summaryRow(
                            icon: "bookmark.fill",
                            color: .blue,
                            title: "Saved",
                            value: "\(stats.saved)"
                        )
                    }
                    
                    summaryRow(
                        icon: "arrow.right.circle.fill",
                        color: Color(hex: "6B4CE5"),
                        title: "Total Swipes",
                        value: "\(stats.totalSwipes)"
                    )
                }
                
                Divider().background(Color.white.opacity(0.25))
                
                HStack {
                    Text("Analyse IA basée sur \(totalSwipes) swipes")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                    Spacer()
                    Text("MOVIQ AI")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(Color(hex: "FFD700"))
                }
            }
            .padding(18)
        }
    }
    
    private func summaryRow(icon: String, color: Color, title: String, value: String) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: 32, height: 32)
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.system(size: 15, weight: .semibold))
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
                Text(value)
                    .font(.system(size: 18, weight: .heavy))
                    .foregroundColor(.white)
            }
            
            Spacer()
        }
    }
}

// Badge récompense (déjà utilisé en Android, version iOS)
struct CinemaAwardBadge: View {
    let text: String
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(hex: "3E2723"),
                            Color(hex: "5D4037")
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .shadow(color: .black.opacity(0.35), radius: 16, x: 0, y: 10)
            
            Text("🏆 \(text)")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(Color(hex: "FFE082"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 58)
    }
}


// MARK: - Preference Sheet Cinéma

// MARK: - Preference Sheet Cinéma (NOUVELLE VERSION)

struct CinemaPreferenceSheet: View {
    let insights: PreferenceInsights?
    let isLoading: Bool
    let totalSwipes: Int
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [
                        Color(hex: "05010B"),
                        Color(hex: "14021E")
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                if isLoading {
                    // Loading state
                    VStack(spacing: 16) {
                        ProgressView()
                            .tint(Color(hex: "FFD700"))
                            .scaleEffect(1.2)
                        Text("MOVIQ analyse vos préférences...")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                    }
                } else if insights == nil {
                    // Not enough data
                    ScrollView {
                        VStack(spacing: 20) {
                            Text("🤖")
                                .font(.system(size: 64))
                            
                            Text("Pas assez de données")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text("Swipe at least 10 movies to generate your cinema preference profile with AI.")
                                .font(.system(size: 14))
                                .foregroundColor(.white.opacity(0.75))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 32)
                            
                            Text("Swipes actuels : \(totalSwipes) / 10")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.5))
                        }
                        .padding(.top, 60)
                        .frame(maxWidth: .infinity)
                    }
                } else if let insights = insights {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 20) {
                            
                            // Bandeau IA
                            HStack(spacing: 10) {
                                ZStack {
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: [
                                                    Color(hex: "FFD700").opacity(0.24),
                                                    Color(hex: "FFB300").opacity(0.10)
                                                ],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .frame(width: 30, height: 30)
                                    
                                    Image(systemName: "brain.head.profile")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(Color(hex: "FFD700"))
                                }
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("MOVIQ · Profil cinéma IA")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(.white)
                                    Text("Interprétation intelligente de vos swipes")
                                        .font(.system(size: 10, weight: .medium))
                                        .foregroundColor(.white.opacity(0.7))
                                }
                                
                                Spacer()
                            }
                            .padding(.top, 20)
                            
                            Text("Votre profil cinéma")
                                .font(.system(size: 26, weight: .heavy))
                                .foregroundColor(.white)
                                .padding(.top, 4)
                            
                            // Analyse / personnalité
                            if !insights.personalityProfile.isEmpty {
                                CinemaSectionCard(title: "Analyse IA", emoji: "🧠") {
                                    Text(insights.personalityProfile)
                                        .font(.system(size: 14))
                                        .foregroundColor(.white.opacity(0.9))
                                        .lineSpacing(4)
                                }
                            }
                            
                            // Genres préférés
                            if !insights.preferredGenres.isEmpty {
                                CinemaSectionCard(title: "Favorite Genres", emoji: "🎬") {
                                    FlexibleChipGrid(items: insights.preferredGenres)
                                }
                            }
                            
                            // Thèmes préférés
                            if !insights.preferredThemes.isEmpty {
                                CinemaSectionCard(title: "Thèmes favoris", emoji: "🎭") {
                                    FlexibleChipGrid(items: insights.preferredThemes)
                                }
                            }
                            
                            // Tone / Duration / Rating
                            CinemaSectionCard(title: "Style de films", emoji: "🎨") {
                                VStack(spacing: 10) {
                                    if !insights.preferredTone.isEmpty {
                                        CinemaInfoRow(
                                            label: "Tonalité",
                                            value: toneLabel(for: insights.preferredTone)
                                        )
                                    }
                                    if !insights.preferredDuration.isEmpty {
                                        CinemaInfoRow(
                                            label: "Durée",
                                            value: durationLabel(for: insights.preferredDuration)
                                        )
                                    }
                                    if !insights.preferredRating.isEmpty {
                                        CinemaInfoRow(
                                            label: "Rating cible",
                                            value: ratingLabel(for: insights.preferredRating)
                                        )
                                    }
                                }
                            }
                            
                            // Preferred eras if available
                            if !insights.preferredEra.isEmpty {
                                CinemaSectionCard(title: "Preferred Eras", emoji: "📅") {
                                    FlexibleChipGrid(items: insights.preferredEra)
                                }
                            }
                            
                            // AI Suggestions
                            if !insights.recommendations.isEmpty {
                                CinemaSectionCard(title: "AI Suggestions", emoji: "💡") {
                                    VStack(alignment: .leading, spacing: 8) {
                                        ForEach(insights.recommendations.indices, id: \.self) { index in
                                            Text("• \(insights.recommendations[index])")
                                                .font(.system(size: 13))
                                                .foregroundColor(.white.opacity(0.9))
                                        }
                                    }
                                }
                            }
                            
                            Spacer(minLength: 30)
                        }
                        .padding(.horizontal, 20)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
        }
    }
    
    // Helpers labels
    
    private func toneLabel(for tone: String) -> String {
        switch tone.lowercased() {
        case "feel-good": return "Feel-good 😊"
        case "dark":      return "Sombre 🌑"
        case "intense":   return "Intense 🔥"
        case "light":     return "Léger ✨"
        default:          return "Équilibré ⚖️"
        }
    }
    
    private func durationLabel(for duration: String) -> String {
        switch duration.lowercased() {
        case "short":  return "Court (< 90 min)"
        case "medium": return "Moyen (90-120 min)"
        case "long":   return "Long (> 120 min)"
        default:       return "Variable"
        }
    }
    
    private func ratingLabel(for rating: String) -> String {
        switch rating.lowercased() {
        case "high":   return "Élevé (8+)"
        case "medium": return "Moyen (6-8)"
        case "low":    return "Peu exigeant (< 6)"
        default:       return "Tous"
        }
    }
}

// Carte section générique (fond sombre + bordure légère)
struct CinemaSectionCard<Content: View>: View {
    let title: String
    let emoji: String
    let content: () -> Content
    
    init(title: String, emoji: String, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.emoji = emoji
        self.content = content
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Text(emoji)
                    .font(.system(size: 20))
                Text(title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                Spacer()
            }
            
            content()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(Color.white.opacity(0.16), lineWidth: 1)
                )
        )
    }
}

// Ligne info (label + value)
struct CinemaInfoRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.white.opacity(0.7))
            Spacer()
            Text(value)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Color(hex: "FFD700"))
        }
    }
}

// Grid de chips (genres, thèmes, etc.)
struct FlexibleChipGrid: View {
    let items: [String]
    
    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 90), spacing: 8)], spacing: 8) {
            ForEach(items, id: \.self) { item in
                Text(item)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(Color(hex: "6B4CE5").opacity(0.4))
                    .cornerRadius(999)
            }
        }
    }
}


// MARK: - FloatingLiquidButton (garde ton style actuel)

struct FloatingLiquidButton: View {
    let icon: String
    let color: Color
    let action: () -> Void
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    isPressed = false
                }
            }
            action()
        }) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                color.opacity(0.9),
                                color.opacity(0.7)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 54, height: 54)
                    .overlay(
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.35),
                                        Color.white.opacity(0.05)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )
                    .shadow(color: color.opacity(0.5), radius: 10, x: 0, y: 6)
                    .shadow(color: .black.opacity(0.4), radius: 14, x: 0, y: 8)
                
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
        .scaleEffect(isPressed ? 0.9 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
    }
}

// MARK: - Placeholders et Helpers déjà présents (MovieDetailPlaceholderView etc.)
// -> Tu peux garder ton MovieDetailPlaceholderView existant tel quel.

// MARK: - Placeholder Views
struct MovieDetailPlaceholderView: View {
    let movie: Movie
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(movie.title)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text(movie.overview)
                        .font(.body)
                    
                    Text("Rating: \(String(format: "%.1f", movie.rating))")
                        .font(.subheadline)
                }
                .padding()
            }
            .navigationTitle("Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Session Summary View
struct RouletteSessionSummaryView: View {
    let stats: SessionStats
    let totalSwipes: Int
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "6B4CE5"), Color(hex: "1a1a2e")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        Text("Session Summary")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.top, 20)
                        
                        VStack(spacing: 16) {
                            StatCard(icon: "heart.fill", color: .green, title: "Liked", value: "\(stats.likes)")
                            StatCard(icon: "xmark.circle.fill", color: .red, title: "Disliked", value: "\(stats.dislikes)")
                            StatCard(icon: "bookmark.fill", color: .blue, title: "Saved", value: "\(stats.saved)")
                            StatCard(icon: "arrow.right.circle.fill", color: Color(hex: "6B4CE5"), title: "Total Swipes", value: "\(stats.totalSwipes)")
                        }
                        .padding(.horizontal, 20)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
        }
    }
}

struct StatCard: View {
    let icon: String
    let color: Color
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
                .frame(width: 50)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
                
                Text(value)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
            }
            
            Spacer()
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(16)
    }
}

// MARK: - Preference Insights View
struct PreferenceInsightsView: View {
    let insights: PreferenceInsights?
    let isLoading: Bool
    let totalSwipes: Int
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "6B4CE5"), Color(hex: "1a1a2e")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                if isLoading {
                    // État de chargement
                    VStack {
                        ProgressView()
                            .tint(.white)
                            .scaleEffect(1.2)
                        Text("Analyzing your preferences...")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white.opacity(0.7))
                            .padding(.top, 16)
                    }
                } else if insights == nil {
                    // Pas assez de données
                    ScrollView {
                        VStack(spacing: 24) {
                            Text("🤖")
                                .font(.system(size: 64))
                            
                            Text("Pas assez de données")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text("Swipe at least 10 movies to generate your preference profile with AI.")
                                .font(.system(size: 14))
                                .foregroundColor(.white.opacity(0.7))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 32)
                            
                            Text("Swipes actuels: \(totalSwipes) / 10")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.5))
                        }
                        .padding(.top, 60)
                        .frame(maxWidth: .infinity)
                    }
                } else if let insights = insights {
                    // Afficher les insights
                    ScrollView {
                        VStack(alignment: .leading, spacing: 24) {
                            Text("Your Movie Profile")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.top, 20)
                            
                            if !insights.preferredGenres.isEmpty {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Preferred Genres")
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(.white)
                                    
                                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 12) {
                                        ForEach(insights.preferredGenres, id: \.self) { genre in
                                            Text(genre)
                                                .font(.system(size: 14, weight: .medium))
                                                .foregroundColor(.white)
                                                .padding(.horizontal, 16)
                                                .padding(.vertical, 10)
                                                .background(Color(hex: "6B4CE5").opacity(0.3))
                                                .cornerRadius(12)
                                        }
                                    }
                                }
                            }
                            
                            if !insights.personalityProfile.isEmpty {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Your Profile")
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(.white)
                                    
                                    Text(insights.personalityProfile)
                                        .font(.system(size: 14, weight: .regular))
                                        .foregroundColor(.white.opacity(0.9))
                                        .padding()
                                        .background(Color.white.opacity(0.1))
                                        .cornerRadius(12)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
        }
    }
}



// MARK: - AI Emotional Tags (iOS version)

func getEmotionalTags(movie: Movie, insights: PreferenceInsights?) -> [String] {
    var tags: [String] = []
    
    let genres = movie.genres.map { $0.lowercased() }
    
    // Tags basés sur genres
    if genres.contains("action") { tags.append("🔥 Intense") }
    if genres.contains("romance") { tags.append("💘 Émotion") }
    if genres.contains("drama") { tags.append("🎭 Profond") }
    if genres.contains("comedy") { tags.append("😂 Léger") }
    if genres.contains("thriller") { tags.append("😱 Suspense") }
    if genres.contains("horror") { tags.append("👻 Peur") }
    if genres.contains("sci-fi") || genres.contains("science fiction") { tags.append("🚀 Sci-Fi") }
    if genres.contains("fantasy") { tags.append("🪄 Fantastique") }
    
    // Boost AI : ajoute un tag spécial si le genre correspond aux préférences IA
    if let insights = insights {
        let preferred = insights.preferredGenres.map { $0.lowercased() }
        if genres.contains(where: { preferred.contains($0) }) {
            tags.append("🤖 AI Match")
        }
    }
    
    // On limite à 3 tags max pour le design
    return Array(tags.prefix(3))
}



// MARK: - Hook Phrase Generator (cinéma premium)

func generateHookPhrase(movie: Movie, insights: PreferenceInsights?) -> String {
    let title = movie.title
    
    // IA Match Score
    let aiScore = getAiMatchScore(movie: movie, insights: insights)
    
    let genre = movie.genres.first ?? ""
    
    if aiScore >= 85 {
        return "💎 Sélection premium – MOVIQ pense que vous allez adorer"
    }
    
    if aiScore >= 75 {
        return "🍿 Un choix recommandé par votre profil cinéma"
    }
    
    if aiScore >= 60 {
        return "🎬 Une découverte qui pourrait vous plaire"
    }
    
    // Fallback personnalisé
    switch genre.lowercased() {
    case "action":
        return "⚡ Préparez-vous, ça va bouger"
    case "romance":
        return "💖 Une histoire pleine d’émotions"
    case "horror":
        return "👀 Osez regarder… si vous en avez le courage"
    case "comedy":
        return "😂 Une bonne dose de fun en approche"
    case "drama":
        return "🎭 Une histoire profonde et touchante"
    case "thriller":
        return "🔪 Tension garantie du début à la fin"
    default:
        return "🎞️ Une proposition pensée juste pour vous"
    }
}

// MARK: - Confetti Animation

struct ConfettiAnimation: View {
    @State private var particles: [ConfettiParticle] = []
    
    struct ConfettiParticle: Identifiable {
        let id: Int
        let color: Color
        let targetX: CGFloat
        let targetY: CGFloat
        let rotation: Double
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(particles) { particle in
                    Circle()
                        .fill(particle.color)
                        .frame(width: 12, height: 12)
                        .offset(
                            x: particle.targetX,
                            y: particle.targetY
                        )
                        .rotationEffect(.degrees(particle.rotation))
                        .opacity(0)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onAppear {
            generateParticles()
        }
    }
    
    private func generateParticles() {
        let colors: [Color] = [
            Color(hex: "FFC107"),
            Color(hex: "6B4CE5"),
            Color(hex: "FF6B6B"),
            Color(hex: "4ECDC4")
        ]
        
        particles = (1...30).map { index in
            let angle = Double.random(in: 0...360)
            let speed = CGFloat.random(in: 100...300)
            let rad = angle * .pi / 180
            return ConfettiParticle(
                id: index,
                color: colors.randomElement() ?? Color(hex: "FFC107"),
                targetX: cos(rad) * speed,
                targetY: sin(rad) * speed + 500,
                rotation: Double.random(in: 0...360)
            )
        }
    }
}

// MARK: - AI Loading Animation

struct AILoadingAnimation: View {
    let swipeAction: SwipeAction?
    @State private var showBadge = true
    @State private var showAIMessage = false
    @State private var badgeScale: CGFloat = 0.8
    @State private var badgeAlpha: Double = 0
    @State private var brainScale: CGFloat = 0.9
    @State private var brainRotation: Double = -5
    @State private var dotsCount = 0
    
    var body: some View {
        ZStack {
            // Badge like/dislike qui disparaît rapidement
            if showBadge {
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    (swipeAction == .like ? Color(hex: "4CAF50") : Color(hex: "F44336"))
                                        .opacity(0.3),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 100
                            )
                        )
                        .frame(width: 200, height: 200)
                    
                    Text(swipeAction == .like ? "❤️" : "👎")
                        .font(.system(size: 80))
                        .scaleEffect(badgeScale)
                        .opacity(badgeAlpha)
                }
                .transition(.scale.combined(with: .opacity))
            }
            
            // Message IA avec animation attractive
            if showAIMessage {
                VStack(spacing: 24) {
                    // Animation de cerveau/IA qui pulse
                    ZStack {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        Color(hex: "6B4CE5").opacity(0.3),
                                        Color(hex: "6B4CE5").opacity(0.1),
                                        Color.clear
                                    ],
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: 60
                                )
                            )
                            .frame(width: 120, height: 120)
                            .scaleEffect(brainScale)
                            .rotationEffect(.degrees(brainRotation))
                        
                        Text("🧠")
                            .font(.system(size: 60))
                    }
                    
                    // Message principal
                    VStack(spacing: 8) {
                        Text("IA en train d'analyser\nvotre profil")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                        
                        // Sous-message
                        Text("Recherche du film parfait...")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white.opacity(0.7))
                            .multilineTextAlignment(.center)
                        
                        // Indicateur de chargement animé
                        Text(String(repeating: ".", count: dotsCount))
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(Color(hex: "FFC107"))
                            .frame(height: 30)
                    }
                }
                .padding(.horizontal, 40)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            // Réinitialiser l'animation à chaque nouveau swipe
            showBadge = true
            showAIMessage = false
            badgeScale = 0.8
            badgeAlpha = 0
            brainScale = 0.9
            brainRotation = -5
            dotsCount = 0
            
            // Animation du badge
            withAnimation(.easeOut(duration: 0.2)) {
                badgeScale = 1.2
                badgeAlpha = 1
            }
            
            // Disparaître le badge après 400ms
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                withAnimation(.easeIn(duration: 0.3)) {
                    showBadge = false
                }
                
                // Afficher le message IA après 200ms
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                        showAIMessage = true
                    }
                }
            }
            
            // Animation du cerveau
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                brainScale = 1.1
            }
            
            withAnimation(.linear(duration: 2.0).repeatForever(autoreverses: true)) {
                brainRotation = 5
            }
            
            // Animation des points
            Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
                withAnimation(.linear(duration: 0.3)) {
                    dotsCount = (dotsCount + 1) % 4
                }
            }
        }
        .onChange(of: swipeAction) { _ in
            // Réinitialiser l'animation à chaque nouveau swipe
            showBadge = true
            showAIMessage = false
            badgeScale = 0.8
            badgeAlpha = 0
            
            // Animation du badge
            withAnimation(.easeOut(duration: 0.2)) {
                badgeScale = 1.2
                badgeAlpha = 1
            }
            
            // Disparaître le badge après 400ms
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                withAnimation(.easeIn(duration: 0.3)) {
                    showBadge = false
                }
                
                // Afficher le message IA après 200ms
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                        showAIMessage = true
                    }
                }
            }
        }
    }
}

// MARK: - Daily Limit Reached Screen

struct DailyLimitReachedView: View {
    let dailyLimit: DailyLimitStatus?
    let onShowStats: () -> Void
    let onBack: () -> Void
    
    @State private var pulseScale: CGFloat = 1.0
    
    var body: some View {
        VStack(spacing: 24) {
            // Trophy animée
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(hex: "FFD700").opacity(0.2),
                                Color(hex: "FFD700").opacity(0.05)
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 80
                        )
                    )
                    .frame(width: 120, height: 120)
                
                Text("🏆")
                    .font(.system(size: 60))
            }
            .scaleEffect(pulseScale)
            .onAppear {
                withAnimation(
                    Animation.easeInOut(duration: 1.5)
                        .repeatForever(autoreverses: true)
                ) {
                    pulseScale = 1.08
                }
            }
            
            // Titre
            Text("Daily limit reached!")
                .font(.system(size: 24, weight: .black))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            
            // Stats
            if let dailyLimit = dailyLimit {
                HStack(spacing: 0) {
                    StatBoxView(
                        label: "Swipes used",
                        value: "\(dailyLimit.spinsUsed)/\(dailyLimit.dailyLimit)",
                        color: Color(hex: "FFD700")
                    )
                    
                    Divider()
                        .frame(height: 40)
                        .overlay(Color.white.opacity(0.15))
                    
                    StatBoxView(
                        label: "Bonus available",
                        value: "\(dailyLimit.bonusSpins)",
                        color: Color(hex: "4CAF50")
                    )
                    
                    Divider()
                        .frame(height: 40)
                        .overlay(Color.white.opacity(0.15))
                    
                    StatBoxView(
                        label: "Streak 🔥",
                        value: "\(dailyLimit.consecutiveDays)d",
                        color: Color(hex: "FF6B6B")
                    )
                }
                .padding(16)
                .background(Color.white.opacity(0.05))
                .cornerRadius(16)
            }
            
            // Message
            VStack(spacing: 8) {
                Text("You've swiped to the max today!")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                
                Text("Come back tomorrow to discover more movies. Keep your streak alive! 🔥")
                    .font(.system(size: 13, weight: .regular))
                    .foregroundColor(.white.opacity(0.75))
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
            }
            
            Spacer()
            
            // Buttons
            HStack(spacing: 12) {
                Button(action: onBack) {
                    Text("Back")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color(hex: "6B4CE5"))
                        .cornerRadius(14)
                }
                
                Button(action: onShowStats) {
                    Text("Stats")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color(hex: "FFD700"))
                        .cornerRadius(14)
                }
            }
        }
        .padding(28)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(hex: "1A0F2E"),
                            Color(hex: "0A0715")
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color(hex: "FFD700").opacity(0.5),
                                    Color(hex: "6B4CE5").opacity(0.3)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5
                        )
                )
                .shadow(color: .black.opacity(0.4), radius: 24, x: 0, y: 12)
        )
        .padding(.horizontal, 20)
    }
}

struct StatBoxView: View {
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 18, weight: .black))
                .foregroundColor(color)
            
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
    }
}
