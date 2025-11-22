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
    
    private let rouletteService = RouletteService.shared
    private var isSwiping = false // Protection contre les swipes simultanés
    private var lastSwipedMovieId: String? // Garder trace du dernier film swipé
    private var lastLoadedMovieId: String? // Garder trace du dernier film chargé (pour éviter les répétitions)
    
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
        
        do {
            // Enregistrer le swipe et obtenir le prochain film
            let next = try await rouletteService.swipeMovie(movieId: movie.id, action: action)
            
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
            
            // Mettre à jour l'affichage
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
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
            
        } catch {
            errorMessage = "Erreur lors du swipe"
            print("Error swiping movie: \(error)")
            // En cas d'erreur, réinitialiser les flags
            lastSwipedMovieId = nil
        }
        
        isSwiping = false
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
        swipeOffset = value.translation
        
        // Rotation basée sur la translation X
        let maxRotation: Double = 30
        rotationAngle = Double(value.translation.width / 15).clamped(to: -maxRotation...maxRotation)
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
        
        if abs(value.translation.width) > threshold {
            // Swipe gauche ou droite
            if value.translation.width > 0 {
                Task { await swipeMovie(movie, action: .like) }
            } else {
                Task { await swipeMovie(movie, action: .dislike) }
            }
        } else if value.translation.height < -threshold {
            // Swipe haut
            Task { await swipeMovie(movie, action: .saveForLater) }
        } else {
            // Retour à la position initiale si le swipe n'est pas assez fort
            withAnimation(.spring()) {
                swipeOffset = .zero
                rotationAngle = 0
            }
        }
    }
}

extension Double {
    func clamped(to range: ClosedRange<Double>) -> Double {
        return min(max(self, range.lowerBound), range.upperBound)
    }
}

