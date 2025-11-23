import Foundation

@MainActor
final class SeriesRecapViewModel: ObservableObject {
    @Published var query: String = ""
    @Published var season: Int = 1
    @Published var episode: Int? = nil
    @Published var videos: [YouTubeVideo] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    private let service: YouTubeService
    
    init(service: YouTubeService = .shared) {
        self.service = service
    }
    
    func search() async {
        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "Please enter a series name."
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            videos = try await service.fetchSeriesRecaps(
                seriesName: query.trimmingCharacters(in: .whitespacesAndNewlines),
                season: season,
                episode: episode
            )
            if videos.isEmpty {
                errorMessage = "No recaps found for this selection."
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
}

