import Foundation

@MainActor
class MovieDetailsViewModel: ObservableObject {
    @Published var movie: Movie?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var watchProviders: WatchProvidersResponse?
    @Published var isLoadingProviders = false
    
    private let recommendationService = RecommendationService.shared
    
    func loadMovieDetails(movieId: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let fullMovie = try await recommendationService.getMovieDetails(movieId: movieId)
            self.movie = fullMovie
            print("✅ Loaded movie details with cast")
        } catch {
            errorMessage = "Impossible de charger les détails du film: \(error.localizedDescription)"
            print("❌ Error loading movie details: \(error)")
        }
        
        isLoading = false
    }
    
    func loadWatchProviders(movieId: String) async {
        isLoadingProviders = true
        
        do {
            let providers = try await recommendationService.getWatchProviders(movieId: movieId)
            self.watchProviders = providers
            print("✅ Loaded watch providers")
        } catch {
            print("❌ Error loading watch providers: \(error)")
            // Don't show error to user, just log it
        }
        
        isLoadingProviders = false
    }
}
