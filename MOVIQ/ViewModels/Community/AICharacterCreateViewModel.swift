import Foundation

@MainActor
class AICharacterCreateViewModel: ObservableObject {
    @Published var movieSearchQuery: String = ""
    @Published var movieSearchResults: [MovieSearchResult] = []
    @Published var selectedMovie: MovieSearchResult? = nil
    @Published var isSearchingMovies: Bool = false
    @Published var showMovieDropdown: Bool = false
    @Published var characterName: String = ""
    @Published var isCreating: Bool = false
    @Published var errorMessage: String? = nil
    
    private var searchTask: Task<Void, Never>?
    private let intelligenceService: PostIntelligenceService
    private let aiService: AiCharacterService
    
    init(intelligenceService: PostIntelligenceService = .shared,
         aiService: AiCharacterService = .shared) {
        self.intelligenceService = intelligenceService
        self.aiService = aiService
    }
    
    func onMovieSearchQueryChange(_ query: String) {
        movieSearchQuery = query
        searchTask?.cancel()
        
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 2 else {
            movieSearchResults = []
            showMovieDropdown = false
            return
        }
        
        searchTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 400_000_000)
            guard let self, !Task.isCancelled else { return }
            await self.searchMovies(query: trimmed)
        }
    }
    
    private func searchMovies(query: String) async {
        isSearchingMovies = true
        do {
            movieSearchResults = try await intelligenceService.searchMovies(query: query)
            showMovieDropdown = !movieSearchResults.isEmpty
        } catch {
            errorMessage = error.localizedDescription
            movieSearchResults = []
            showMovieDropdown = false
        }
        isSearchingMovies = false
    }
    
    func selectMovie(_ movie: MovieSearchResult) {
        selectedMovie = movie
        movieSearchQuery = movie.title
        showMovieDropdown = false
        movieSearchResults = []
    }
    
    func clearMovieSelection() {
        selectedMovie = nil
        movieSearchQuery = ""
        showMovieDropdown = false
        movieSearchResults = []
    }
    
    var canCreate: Bool {
        selectedMovie != nil && !characterName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isCreating
    }
    
    func createCharacter() async throws -> AiCharacter {
        guard let movie = selectedMovie else {
            throw NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Select a movie first"])
        }
        let name = characterName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else {
            throw NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Enter a character name"])
        }
        
        isCreating = true
        errorMessage = nil
        defer { isCreating = false }
        
        let request = CreateAiCharacterRequest(name: name, sourceMedia: movie.title, tmdbId: movie.id)
        do {
            let character = try await aiService.createCharacter(request: request)
            return character
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }
}
