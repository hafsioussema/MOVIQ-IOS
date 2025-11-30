import Foundation

@MainActor
final class VideoReviewsViewModel: ObservableObject {
    @Published var movieName: String = ""
    @Published var movieSearchResults: [TvdbMediaResult] = []
    @Published var selectedMovie: TvdbMediaResult? = nil
    @Published var videos: [YouTubeVideo] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    private let service: YouTubeService
    private let apiService: APIService
    private var searchTask: Task<Void, Never>?
    
    init(service: YouTubeService = .shared, apiService: APIService = .shared) {
        self.service = service
        self.apiService = apiService
    }
    
    func searchMovies(query: String) {
        self.movieName = query
        searchTask?.cancel()
        
        guard query.count >= 2 else {
            movieSearchResults = []
            return
        }
        
        searchTask = Task {
            try? await Task.sleep(nanoseconds: 400_000_000) // 400ms debounce
            if Task.isCancelled { return }
            
            do {
                let results = try await apiService.searchTvdb(query: query)
                // Filter only movies
                movieSearchResults = results.filter { $0.type == "movie" }
            } catch {
                print("Movie search error: \(error)")
            }
        }
    }
    
    func selectMovie(_ movie: TvdbMediaResult) {
        selectedMovie = movie
        movieName = movie.name
        movieSearchResults = []
    }
    
    func search() async {
        let searchQuery = selectedMovie?.name ?? movieName
        
        guard !searchQuery.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "Please enter or select a movie."
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            videos = try await service.fetchMovieReviews(
                movieName: searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
            )
            if videos.isEmpty {
                errorMessage = "No reviews found for this movie."
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func reset() {
        videos = []
        errorMessage = nil
        movieSearchResults = []
        selectedMovie = nil
    }
}

