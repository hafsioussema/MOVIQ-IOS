import Foundation

@MainActor
class WatchlistViewModel: ObservableObject {
    @Published var watchlists: [Watchlist] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let recommendationService = RecommendationService.shared
    
    func loadWatchlists() async {
        isLoading = true
        errorMessage = nil
        
        do {
            watchlists = try await recommendationService.getUserWatchlists()
            print("✅ Loaded \(watchlists.count) watchlists")
        } catch {
            errorMessage = "Impossible de charger les playlists: \(error.localizedDescription)"
            print("❌ Error loading watchlists: \(error)")
        }
        
        isLoading = false
    }
    
    func createWatchlist(name: String, description: String? = nil) async -> Bool {
        isLoading = true
        errorMessage = nil
        
        do {
            let watchlist = try await recommendationService.createWatchlist(name: name, description: description)
            watchlists.append(watchlist)
            isLoading = false
            return true
        } catch {
            errorMessage = "Impossible de créer la playlist: \(error.localizedDescription)"
            print("❌ Error creating watchlist: \(error)")
            isLoading = false
            return false
        }
    }
    
    func addMovieToWatchlist(movieId: String, watchlistId: String? = nil, watchlistName: String? = nil) async -> Bool {
        errorMessage = nil
        
        do {
            let watchlist = try await recommendationService.addMovieToWatchlist(
                movieId: movieId,
                watchlistId: watchlistId,
                watchlistName: watchlistName
            )
            
            // Update the watchlist in the list
            if let index = watchlists.firstIndex(where: { $0.id == watchlist.id }) {
                watchlists[index] = watchlist
            } else {
                watchlists.append(watchlist)
            }
            
            print("✅ Movie added to watchlist")
            return true
        } catch {
            errorMessage = "Impossible d'ajouter le film: \(error.localizedDescription)"
            print("❌ Error adding movie to watchlist: \(error)")
            return false
        }
    }
    
    func removeMovieFromWatchlist(movieId: String, watchlistId: String) async -> Bool {
        errorMessage = nil
        
        do {
            let watchlist = try await recommendationService.removeMovieFromWatchlist(
                movieId: movieId,
                watchlistId: watchlistId
            )
            
            // Update the watchlist in the list
            if let index = watchlists.firstIndex(where: { $0.id == watchlist.id }) {
                watchlists[index] = watchlist
            }
            
            print("✅ Movie removed from watchlist")
            return true
        } catch {
            errorMessage = "Impossible de retirer le film: \(error.localizedDescription)"
            print("❌ Error removing movie from watchlist: \(error)")
            return false
        }
    }
    
    func deleteWatchlist(watchlistId: String) async -> Bool {
        errorMessage = nil
        
        do {
            let success = try await recommendationService.deleteWatchlist(watchlistId: watchlistId)
            if success {
                watchlists.removeAll { $0.id == watchlistId }
                print("✅ Watchlist deleted")
            }
            return success
        } catch {
            errorMessage = "Impossible de supprimer la playlist: \(error.localizedDescription)"
            print("❌ Error deleting watchlist: \(error)")
            return false
        }
    }
}

