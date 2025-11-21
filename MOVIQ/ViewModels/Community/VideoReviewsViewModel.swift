import Foundation

@MainActor
final class VideoReviewsViewModel: ObservableObject {
    @Published var movieName: String = ""
    @Published var videos: [YouTubeVideo] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    private let service: YouTubeService
    
    init(service: YouTubeService = .shared) {
        self.service = service
    }
    
    func search() async {
        guard !movieName.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "Please enter a movie name."
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            videos = try await service.fetchMovieReviews(
                movieName: movieName.trimmingCharacters(in: .whitespacesAndNewlines)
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
    }
}

