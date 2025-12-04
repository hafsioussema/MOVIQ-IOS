import Foundation
import SwiftUI

@MainActor
class RouletteViewModel: ObservableObject {
    @Published var currentMovie: Movie?
    @Published var nextMovie: Movie?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var swipeOffset = CGSize.zero
    @Published var rotationAngle: Double = 0
    
    // Session statistics
    @Published var totalSwipes = 0
    @Published var totalLikes = 0
    @Published var totalDislikes = 0
    @Published var sessionStats = SessionStats()
    
    // Blind mode
    @Published var blindMode = false
    
    // AI Preference Insights
    @Published var preferenceInsights: PreferenceInsights?
    @Published var isLoadingInsights = false
    
    // Daily Limit Status
    @Published var dailyLimitStatus: DailyLimitStatus?
    
    // AI Recommendations for Surprise Box
    @Published var aiRecommendations: [Movie] = []
    @Published var isLoadingRecommendations = false
    
    // Message de watchlist pour feedback utilisateur
    @Published var watchlistMessage: String? = nil
    
    private let rouletteService = RouletteService.shared
    private let recommendationService = RecommendationService.shared
    
    // Cache pour l'ID de la watchlist "watchlist" pour éviter de la recréer
    private var cachedWatchlistId: String?
    private var isSwiping = false // Protection contre les swipes simultanés
    private var lastSwipedMovieId: String? // Garder trace du dernier film swipé
    private var lastLoadedMovieId: String? // Garder trace du dernier film chargé (pour éviter les répétitions)
    
    // MARK: - Blind Mode
    func toggleBlindMode() {
        blindMode.toggle()
    }
    
    // MARK: - Progress
    func getProgressPercentage() -> Double {
        let total = totalSwipes
        switch total {
        case 0..<5: return Double(total) / 5.0 * 0.2
        case 5..<10: return 0.2 + (Double(total - 5) / 5.0 * 0.3)
        case 10..<20: return 0.5 + (Double(total - 10) / 10.0 * 0.3)
        case 20..<50: return 0.8 + (Double(total - 20) / 30.0 * 0.2)
        default: return min(1.0, Double(total) / 100.0)
        }
    }
    
    func loadNextMovie() async {
        // Empêcher les chargements multiples simultanés
        guard !isLoading else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            // Exclure le dernier film chargé pour éviter les répétitions
            let excludeId = lastLoadedMovieId
            let movie = try await rouletteService.getNextMovie(excludeMovieId: excludeId)
            
            // Vérifier que le film n'est pas le même que celui actuellement affiché
            guard currentMovie?.id != movie.id else {
                print("⚠️ Le film chargé est le même que le film actuel (\(movie.id)), ignoré")
                isLoading = false
                return
            }
            
            // Mettre à jour le film actuel
            currentMovie = movie
            errorMessage = nil // Réinitialiser l'erreur si on a un film
            
            // Précharger le suivant en arrière-plan uniquement si on n'a pas déjà un nextMovie valide
            if nextMovie == nil || nextMovie?.id == movie.id {
                await preloadNextMovie(excluding: [movie.id])
            }
            
            // Mettre à jour le cache du dernier film chargé (pour éviter les répétitions)
            lastLoadedMovieId = movie.id
            
        } catch {
            // Vérifier si c'est une erreur 404 (aucun film disponible)
            let errorMsg = error.localizedDescription
            if errorMsg.contains("404") || errorMsg.contains("Not Found") || errorMsg.contains("Aucun film") {
                errorMessage = "Aucun film disponible pour le moment. Vous avez peut-être swipé tous les films disponibles !"
            } else {
                errorMessage = "Erreur lors du chargement du film: \(errorMsg)"
            }
            currentMovie = nil
            print("Error loading movie: \(error)")
        }
        
        isLoading = false
    }
    
    func swipeMovie(_ movie: Movie, action: SwipeAction) async {
        // Empêcher les swipes simultanés
        guard !isSwiping else {
            print("⚠️ Swipe déjà en cours, ignoré")
            return
        }
        
        // Vérifier que le film à swiper correspond bien au film actuel
        guard currentMovie?.id == movie.id else {
            print("⚠️ Tentative de swipe sur un film différent du film actuel (actuel: \(currentMovie?.id ?? "nil"), swipé: \(movie.id))")
            return
        }
        
        // Vérifier que le film n'a pas déjà été swipé récemment
        if let lastSwipedId = lastSwipedMovieId, lastSwipedId == movie.id {
            print("⚠️ Film \(movie.id) déjà swipé récemment, ignoré")
            return
        }
        
        isSwiping = true
        let swipedMovieId = movie.id
        lastSwipedMovieId = swipedMovieId
        
        // Update session stats
        updateSessionStats(action: action, movie: movie)
        
        // Si c'est un swipe vers le haut (saveForLater), ajouter à la watchlist "watchlist"
        if action == .saveForLater {
            await addMovieToWatchlist(movieId: movie.id, movieTitle: movie.title)
        }
        
        do {
            // Enregistrer le swipe et obtenir le prochain film
            let response = try await rouletteService.swipeMovie(movieId: movie.id, action: action)
            let next = response.movie
            
            // Capturer le dailyLimit depuis la réponse
            if let dailyLimit = response.dailyLimit {
                self.dailyLimitStatus = dailyLimit
            }
            
            // Vérification critique : le film retourné ne doit pas être le même que celui swipé
            guard next.id != swipedMovieId else {
                print("⚠️ Le backend a retourné le même film que celui swipé (\(swipedMovieId)), chargement d'un nouveau film...")
                
                // Attendre un peu pour que le backend mette à jour sa base de données
                try? await Task.sleep(nanoseconds: 300_000_000) // 0.3 secondes
                
                // Charger un nouveau film en excluant le film swipé
                let newMovie = try await rouletteService.getNextMovie(excludeMovieId: swipedMovieId)
                
                // Vérifier à nouveau que le nouveau film est différent
                if newMovie.id == swipedMovieId {
                    // Si toujours le même, utiliser nextMovie s'il existe et est différent
                    if let preloaded = nextMovie, preloaded.id != swipedMovieId {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            currentMovie = preloaded
                            nextMovie = nil
                            swipeOffset = .zero
                            rotationAngle = 0
                        }
                        // Précharger un nouveau film
                        await preloadNextMovie(excluding: [swipedMovieId, preloaded.id])
                    } else {
                        // Dernier recours : recharger depuis le début
                        print("⚠️ Impossible de charger un nouveau film, rechargement complet...")
                        await loadNextMovie()
                    }
                } else {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        currentMovie = newMovie
                        nextMovie = nil
                        swipeOffset = .zero
                        rotationAngle = 0
                    }
                    // Précharger le suivant
                    await preloadNextMovie(excluding: [swipedMovieId, newMovie.id])
                }
                
                isSwiping = false
                return
            }
            
            // Le film retourné est différent, procéder normalement
            // Utiliser nextMovie préchargé s'il existe et est différent du film swipé et du next retourné
            let finalMovie: Movie
            if let preloaded = nextMovie,
               preloaded.id != swipedMovieId,
               preloaded.id != next.id,
               preloaded.id != currentMovie?.id {
                // Le film préchargé est toujours valide, l'utiliser
                finalMovie = preloaded
                nextMovie = next // Le next retourné devient le nouveau nextMovie
            } else {
                // Utiliser directement le film retourné par le serveur
                finalMovie = next
                nextMovie = nil // On va précharger un nouveau film
            }
            
            // Mettre à jour l'affichage avec animation fluide
            withAnimation(.spring(response: 0.4, dampingFraction: 0.85, blendDuration: 0.1)) {
                currentMovie = finalMovie
                swipeOffset = .zero
                rotationAngle = 0
            }
            
            // Précharger le film suivant si nextMovie est nil
            if nextMovie == nil {
                await preloadNextMovie(excluding: [swipedMovieId, finalMovie.id])
            }
            
            // Haptic feedback
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
            
            // Load insights if we have enough swipes
            if totalSwipes >= 10 && preferenceInsights == nil {
                await loadPreferenceInsights()
            }
            
        } catch {
            // Vérifier si c'est une erreur de limite quotidienne atteinte
            let errorMsg = error.localizedDescription
            if errorMsg.contains("Limite quotidienne") || errorMsg.contains("400") {
                print("✅ Daily limit reached, loading status...")
                // Charger le dailyLimitStatus immédiatement
                do {
                    let status = try await rouletteService.getDailyLimitStatus()
                    self.dailyLimitStatus = status
                    self.currentMovie = nil  // Afficher l'écran une fois le status chargé
                    print("✅ Daily limit status loaded: \(status.spinsUsed)/\(status.dailyLimit)")
                } catch {
                    print("❌ Error loading daily limit status: \(error)")
                    // Même en cas d'erreur, afficher l'écran de limite
                    self.currentMovie = nil
                }
            } else {
                errorMessage = "Error swiping movie"
            }
            print("Error swiping movie: \(error)")
            // En cas d'erreur, réinitialiser les flags
            lastSwipedMovieId = nil
        }
        
        isSwiping = false
    }
    
    // MARK: - Session Stats
    private func updateSessionStats(action: SwipeAction, movie: Movie) {
        totalSwipes += 1
        sessionStats = SessionStats(
            likes: action == .like ? sessionStats.likes + 1 : sessionStats.likes,
            dislikes: action == .dislike ? sessionStats.dislikes + 1 : sessionStats.dislikes,
            saved: action == .saveForLater ? sessionStats.saved + 1 : sessionStats.saved,
            totalSwipes: totalSwipes,
            preferredGenres: sessionStats.preferredGenres
        )
        
        if action == .like {
            totalLikes += 1
        } else if action == .dislike {
            totalDislikes += 1
        }
    }
    
    // MARK: - Daily Limit Status
    func loadDailyLimitStatus() async {
        do {
            let status = try await rouletteService.getDailyLimitStatus()
            self.dailyLimitStatus = status
            print("✅ Daily limit status loaded on startup: \(status.spinsUsed)/\(status.dailyLimit)")
            
            // Si la limite est déjà atteinte, afficher l'écran directement
            if !status.canSpin {
                print("⚠️ User has reached daily limit")
                self.currentMovie = nil
            }
        } catch {
            print("❌ Error loading daily limit status: \(error)")
        }
    }
    
    // MARK: - Preference Insights
    func loadPreferenceInsights() async {
        guard !isLoadingInsights else { return }
        isLoadingInsights = true
        
        do {
            let insights = try await rouletteService.getPreferenceInsights()
            preferenceInsights = insights
            print("✅ Insights loaded: \(insights?.preferredGenres.count ?? 0) genres")
        } catch {
            print("❌ Error loading insights: \(error)")
        }
        
        isLoadingInsights = false
    }
    
    func analyzePreferences() async {
        guard !isLoadingInsights else { return }
        isLoadingInsights = true
        
        do {
            let insights = try await rouletteService.analyzePreferences()
            preferenceInsights = insights
            print("✅ Analysis completed: \(insights.preferredGenres.count) genres")
        } catch {
            print("❌ Error analyzing preferences: \(error)")
        }
        
        isLoadingInsights = false
    }
    
    // MARK: - Load AI Recommendations
    func loadAIRecommendations(limit: Int = 5) async {
        guard !isLoadingRecommendations else { return }
        isLoadingRecommendations = true
        
        do {
            let movies = try await recommendationService.getAIRecommendations(limit: limit)
            aiRecommendations = movies
            print("✅ AI Recommendations loaded: \(movies.count) movies")
        } catch {
            print("❌ Error loading AI recommendations: \(error)")
            aiRecommendations = []
        }
        
        isLoadingRecommendations = false
    }
    
    // MARK: - Watchlist Management
    /**
     * Obtient ou crée la watchlist "watchlist" une seule fois
     * Retourne l'ID de la watchlist
     */
    private func getOrCreateWatchlist() async -> String? {
        // Si on a déjà l'ID en cache, l'utiliser
        if let cachedId = cachedWatchlistId {
            return cachedId
        }
        
        do {
            // Récupérer toutes les watchlists
            let watchlists = try await recommendationService.getUserWatchlists()
            
            // Chercher la watchlist "watchlist"
            if let existingWatchlist = watchlists.first(where: { $0.name == "watchlist" }) {
                // Si elle existe, mettre en cache son ID
                cachedWatchlistId = existingWatchlist.id
                print("✅ Watchlist 'watchlist' trouvée (ID: \(existingWatchlist.id))")
                return existingWatchlist.id
            } else {
                // Si elle n'existe pas, la créer
                let newWatchlist = try await recommendationService.createWatchlist(
                    name: "watchlist",
                    description: "Ma watchlist automatique"
                )
                cachedWatchlistId = newWatchlist.id
                print("✅ Watchlist 'watchlist' créée (ID: \(newWatchlist.id))")
                return newWatchlist.id
            }
        } catch {
            print("❌ Erreur lors de la récupération/création de la watchlist: \(error)")
            return nil
        }
    }
    
    /**
     * Ajoute un film à la watchlist "watchlist" (créée automatiquement si nécessaire)
     */
    func addMovieToWatchlist(movieId: String, movieTitle: String? = nil) async {
        do {
            // Obtenir ou créer la watchlist "watchlist"
            guard let watchlistId = await getOrCreateWatchlist() else {
                watchlistMessage = "❌ Impossible d'ajouter le film"
                print("❌ Impossible d'obtenir l'ID de la watchlist")
                return
            }
            
            // Ajouter le film en utilisant l'ID de la watchlist
            _ = try await recommendationService.addMovieToWatchlist(
                movieId: movieId,
                watchlistId: watchlistId,
                watchlistName: nil
            )
            let title = movieTitle ?? "Film"
            watchlistMessage = "✅ \(title) ajouté à 'Ma Watchlist'"
            print("✅ Film ajouté à la watchlist 'watchlist' (ID: \(watchlistId))")
        } catch {
            watchlistMessage = "❌ Erreur: \(error.localizedDescription)"
            print("❌ Erreur lors de l'ajout à la watchlist: \(error)")
        }
    }
    
    func clearWatchlistMessage() {
        watchlistMessage = nil
    }
    
    // MARK: - Reset Swipes
    func resetSwipes() async {
        do {
            let success = try await rouletteService.resetSwipes()
            if success {
                // Réinitialiser les stats locales
                totalSwipes = 0
                totalLikes = 0
                totalDislikes = 0
                sessionStats = SessionStats()
                preferenceInsights = nil
                cachedWatchlistId = nil
                
                // Recharger un nouveau film
                await loadNextMovie()
                
                watchlistMessage = "✅ Swipes réinitialisés avec succès"
                print("✅ Swipes réinitialisés avec succès")
            }
        } catch {
            watchlistMessage = "❌ Erreur: \(error.localizedDescription)"
            print("❌ Erreur lors de la réinitialisation: \(error)")
        }
    }
    
    // Helper pour précharger le film suivant en excluant certains IDs
    private func preloadNextMovie(excluding excludedIds: [String] = []) async {
        do {
            // Exclure le film actuellement affiché pour éviter les répétitions
            let currentMovieId = currentMovie?.id
            
            // Utiliser le premier ID de la liste d'exclusion ou le film actuel
            let excludeId = excludedIds.first ?? currentMovieId
            
            let preloaded = try await rouletteService.getNextMovie(excludeMovieId: excludeId)
            
            // Vérifier que le film préchargé n'est pas dans la liste d'exclusion
            let allExcludedIds = excludedIds + (currentMovieId != nil ? [currentMovieId!] : [])
            guard !allExcludedIds.contains(preloaded.id) else {
                print("⚠️ Film préchargé \(preloaded.id) est dans la liste d'exclusion, ignoré")
                return
            }
            
            // S'assurer que le film préchargé est différent du film actuel
            guard currentMovie?.id != preloaded.id else {
                print("⚠️ Film préchargé \(preloaded.id) est identique au film actuel, ignoré")
                return
            }
            
            nextMovie = preloaded
            print("✅ Film préchargé: \(preloaded.title) (ID: \(preloaded.id))")
        } catch {
            print("Error preloading next movie: \(error)")
        }
    }
    
    func updateDragGesture(_ value: DragGesture.Value) {
        // Update immédiatement pour une réactivité maximale
        swipeOffset = value.translation
        
        // Rotation basée sur la translation X avec courbe plus douce
        let maxRotation: Double = 25
        let rotationFactor = value.translation.width / 12
        rotationAngle = Double(rotationFactor).clamped(to: -maxRotation...maxRotation)
        
        // Haptic feedback léger pendant le drag si on dépasse un seuil
        if abs(value.translation.width) > 80 && abs(value.translation.width) < 120 {
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
        }
    }
    
    func handleSwipeEnd(_ value: DragGesture.Value, movie: Movie) {
        // Vérifier que le film correspond bien au film actuel avant de traiter le swipe
        guard currentMovie?.id == movie.id else {
            print("⚠️ Tentative de swipe sur un film qui n'est plus actuel")
            // Réinitialiser la position
            withAnimation(.spring()) {
                swipeOffset = .zero
                rotationAngle = 0
            }
            return
        }
        
        // Vérifier qu'un swipe n'est pas déjà en cours
        guard !isSwiping else {
            print("⚠️ Swipe déjà en cours, réinitialisation de la position")
            withAnimation(.spring()) {
                swipeOffset = .zero
                rotationAngle = 0
            }
            return
        }
        
        let threshold: CGFloat = 100
        
        // Calculer la vélocité pour un swipe plus naturel
        let velocity = value.predictedEndTranslation.width - value.translation.width
        let hasEnoughVelocity = abs(velocity) > 500
        
        if abs(value.translation.width) > threshold || (abs(value.translation.width) > 50 && hasEnoughVelocity) {
            // Swipe gauche ou droite - animation de sortie fluide
            let direction: CGFloat = value.translation.width > 0 ? 1 : -1
            let screenWidth: CGFloat = UIScreen.main.bounds.width
            
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                swipeOffset = CGSize(width: direction * screenWidth * 1.5, height: value.translation.height)
                rotationAngle = Double(direction * 35)
            }
            
            // Swipe après une courte animation
            if value.translation.width > 0 {
                Task { await swipeMovie(movie, action: .like) }
            } else {
                Task { await swipeMovie(movie, action: .dislike) }
            }
        } else if value.translation.height < -threshold {
            // Swipe haut - animation de sortie fluide
            let screenHeight: CGFloat = UIScreen.main.bounds.height
            
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                swipeOffset = CGSize(width: value.translation.width, height: -screenHeight * 1.5)
            }
            
            Task { await swipeMovie(movie, action: .saveForLater) }
        } else {
            // Retour à la position initiale si le swipe n'est pas assez fort - animation fluide
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8, blendDuration: 0.1)) {
                swipeOffset = .zero
                rotationAngle = 0
            }
        }
    }
    
    // MARK: - Button Swipe (with animation)
    func swipeMovieWithAnimation(action: SwipeAction) {
        guard let movie = currentMovie else {
            print("⚠️ Aucun film actuel pour le swipe")
            return
        }
        
        // Vérifier qu'un swipe n'est pas déjà en cours
        guard !isSwiping else {
            print("⚠️ Swipe déjà en cours, ignoré")
            return
        }
        
        // Vérifier que le film n'a pas déjà été swipé récemment
        if let lastSwipedId = lastSwipedMovieId, lastSwipedId == movie.id {
            print("⚠️ Film \(movie.id) déjà swipé récemment, ignoré")
            return
        }
        
        let direction: CGFloat = action == .like ? 1 : -1
        let screenWidth: CGFloat = UIScreen.main.bounds.width
        
        // Animation de sortie
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            swipeOffset = CGSize(width: direction * screenWidth * 1.5, height: 0)
            rotationAngle = Double(direction * 35)
        }
        
        // Swipe après une courte animation (même timing que le swipe manuel)
        Task {
            // Attendre un peu pour que l'animation commence (même timing que handleSwipeEnd)
            try? await Task.sleep(nanoseconds: 150_000_000) // 0.15 secondes
            await swipeMovie(movie, action: action)
        }
    }
}

extension Double {
    func clamped(to range: ClosedRange<Double>) -> Double {
        return min(max(self, range.lowerBound), range.upperBound)
    }
}

