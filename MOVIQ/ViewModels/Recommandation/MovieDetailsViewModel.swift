import Foundation

@MainActor
class MovieDetailsViewModel: ObservableObject {
    @Published var movie: Movie?
    @Published var isLoading = false
    @Published var errorMessage: String?
<<<<<<< HEAD
    
    private let recommendationService = RecommendationService.shared
=======
    @Published var watchProviders: WatchProvidersResponse?
    @Published var isLoadingProviders = false
    @Published var rottenTomatoesData: RottenTomatoesData?
    @Published var isLoadingRottenTomatoes = false
    @Published var rottenTomatoesError: String?
    @Published var movieVideos: MovieVideosResponse?
    @Published var isLoadingVideos = false
    
    private let apiService = APIService.shared
>>>>>>> origin/main
    
    func loadMovieDetails(movieId: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
<<<<<<< HEAD
            let fullMovie = try await recommendationService.getMovieDetails(movieId: movieId)
=======
            let fullMovie: Movie = try await apiService.makeRequest(endpoint: "/api/recommendations/details/\(movieId)")
>>>>>>> origin/main
            self.movie = fullMovie
            print("✅ Loaded movie details with cast")
        } catch {
            errorMessage = "Impossible de charger les détails du film: \(error.localizedDescription)"
            print("❌ Error loading movie details: \(error)")
        }
        
        isLoading = false
    }
<<<<<<< HEAD
=======
    
    func loadWatchProviders(movieId: String) async {
        isLoadingProviders = true
        
        do {
            let providers: WatchProvidersResponse = try await apiService.makeRequest(endpoint: "/api/recommendations/watch-providers/\(movieId)")
            self.watchProviders = providers
            print("✅ Loaded watch providers")
        } catch {
            print("❌ Error loading watch providers: \(error)")
        }
        
        isLoadingProviders = false
    }
    
    func loadRottenTomatoesReviews(movieTitle: String, year: Int? = nil) async {
        isLoadingRottenTomatoes = true
        rottenTomatoesError = nil
        
        do {
            var endpoint = "/api/recommendations/reviews/rotten-tomatoes?movieTitle=\(movieTitle.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? movieTitle)"
            if let year = year {
                endpoint += "&year=\(year)"
            }
            let rtData: RottenTomatoesData = try await apiService.makeRequest(endpoint: endpoint)
            self.rottenTomatoesData = rtData
            print("✅ Loaded Rotten Tomatoes reviews - Critics: \(rtData.rottenTomatoesScore)%, Audience: \(rtData.audienceScore)%")
        } catch {
            rottenTomatoesError = "Impossible de charger les critiques Rotten Tomatoes"
            print("❌ Error loading Rotten Tomatoes reviews: \(error)")
        }
        
        isLoadingRottenTomatoes = false
    }
    
    func loadMovieVideos(movieId: String) async {
        isLoadingVideos = true
        
        do {
            let videos: MovieVideosResponse = try await apiService.makeRequest(endpoint: "/api/recommendations/videos/\(movieId)")
            self.movieVideos = videos
            print("✅ Loaded movie videos - \(videos.videos.count) videos, \(videos.trailers.count) trailers")
        } catch {
            print("❌ Error loading movie videos: \(error)")
        }
        
        isLoadingVideos = false
    }
>>>>>>> origin/main
}
