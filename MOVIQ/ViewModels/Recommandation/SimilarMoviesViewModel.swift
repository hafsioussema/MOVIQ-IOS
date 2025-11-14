import Foundation

@MainActor
class SimilarMoviesViewModel: ObservableObject {
    @Published var similarMovies: [Movie] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let recommendationService = RecommendationService.shared
    
    func loadSimilarMovies(for movieId: String, limit: Int = 10) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let movies = try await recommendationService.getSimilarMovies(movieId: movieId, limit: limit)
            self.similarMovies = movies
            print("✅ Loaded \(movies.count) similar movies")
        } catch {
            errorMessage = "Impossible de charger les films similaires: \(error.localizedDescription)"
            print("❌ Error loading similar movies: \(error)")
            self.similarMovies = []
        }
        
        isLoading = false
    }
}
