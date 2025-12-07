import Foundation

@MainActor
final class SeriesRecapViewModel: ObservableObject {
    @Published var query: String = ""
    @Published var seriesSearchResults: [TvdbMediaResult] = []
    @Published var selectedSeries: TvdbMediaResult? = nil
    @Published var season: Int = 1
    @Published var episode: Int? = nil
    @Published var videos: [YouTubeVideo] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    @Published var availableSeasons: [Int] = []
    @Published var availableEpisodes: [Int] = []
    
    private var seriesDetails: TvdbSeriesDetails? = nil
    
    private let service: YouTubeService
    private let apiService: APIService
    private var searchTask: Task<Void, Never>?
    
    init(service: YouTubeService = .shared, apiService: APIService = .shared) {
        self.service = service
        self.apiService = apiService
    }
    
    func searchSeries(query: String) {
        self.query = query
        searchTask?.cancel()
        
        guard query.count >= 2 else {
            seriesSearchResults = []
            return
        }
        
        searchTask = Task {
            try? await Task.sleep(nanoseconds: 400_000_000) // 400ms debounce
            if Task.isCancelled { return }
            
            do {
                let results = try await apiService.searchTvdb(query: query)
                // Filter only series
                seriesSearchResults = results.filter { $0.type == "series" }
            } catch {
                print("Series search error: \(error)")
            }
        }
    }
    
    func selectSeries(_ series: TvdbMediaResult) async {
        selectedSeries = series
        query = series.name
        seriesSearchResults = []
        isLoading = true
        errorMessage = nil
        
        do {
            // Assuming the ID is numeric for series details endpoint
            if let id = Int(series.id) {
                let details = try await apiService.getSeriesDetails(id: id)
                self.seriesDetails = details
                self.availableSeasons = details.seasons.map { $0.seasonNumber }
                
                // Default to first season
                if let firstSeason = availableSeasons.first {
                    self.season = firstSeason
                    updateAvailableEpisodes(for: firstSeason)
                } else {
                    self.availableSeasons = [1]
                    self.availableEpisodes = Array(1...25) // Fallback
                }
            }
        } catch {
            errorMessage = "Failed to load series details: \(error.localizedDescription)"
            // Fallback
            self.availableSeasons = Array(1...20)
            self.availableEpisodes = Array(1...25)
        }
        
        isLoading = false
    }
    
    func updateAvailableEpisodes(for season: Int) {
        self.season = season
        if let details = seriesDetails,
           let seasonData = details.seasons.first(where: { $0.seasonNumber == season }) {
            self.availableEpisodes = Array(1...seasonData.episodeCount)
        } else {
            self.availableEpisodes = Array(1...25) // Fallback
        }
        self.episode = nil // Reset episode selection
    }
    
    func search() async {
        let searchQuery = selectedSeries?.name ?? query
        
        guard !searchQuery.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "Please enter or select a series."
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            videos = try await service.fetchSeriesRecaps(
                seriesName: searchQuery.trimmingCharacters(in: .whitespacesAndNewlines),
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

