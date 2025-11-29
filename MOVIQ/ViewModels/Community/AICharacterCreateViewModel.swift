import Foundation

@MainActor
class AICharacterCreateViewModel: ObservableObject {
    @Published var movieSearchQuery: String = ""
    @Published var movieSearchResults: [TvdbMediaResult] = []
    @Published var selectedMovie: TvdbMediaResult? = nil
    @Published var isSearchingMovies: Bool = false
    @Published var showMovieDropdown: Bool = false
    @Published var characters: [TvdbCharacterResult] = []
    @Published var selectedCharacter: TvdbCharacterResult? = nil
    @Published var isLoadingCharacters: Bool = false
    @Published var showCharacterDropdown: Bool = false
    @Published var isCreating: Bool = false
    @Published var errorMessage: String? = nil
    
    private var searchTask: Task<Void, Never>?
    private let tvdbService: TvdbService
    private let aiService: AiCharacterService
    
    init(tvdbService: TvdbService = .shared,
         aiService: AiCharacterService = .shared) {
        self.tvdbService = tvdbService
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
        print("🔍 Searching movies with query: '\(query)'")
        isSearchingMovies = true
        errorMessage = nil
        do {
            let results = try await tvdbService.search(query: query)
            movieSearchResults = Array(results.prefix(4))
            print("✅ Search success. Found \(results.count) results. Showing top \(movieSearchResults.count).")
            showMovieDropdown = !movieSearchResults.isEmpty
        } catch {
            print("❌ Search failed: \(error.localizedDescription)")
            errorMessage = error.localizedDescription
            movieSearchResults = []
            showMovieDropdown = false
        }
        isSearchingMovies = false
    }
    
    func selectMovie(_ movie: TvdbMediaResult) {
        selectedMovie = movie
        movieSearchQuery = movie.name
        showMovieDropdown = false
        movieSearchResults = []
        characters = []
        selectedCharacter = nil
        showCharacterDropdown = false
        Task { [weak self] in
            await self?.loadCharacters(for: movie)
        }
    }
    
    func clearMovieSelection() {
        selectedMovie = nil
        movieSearchQuery = ""
        showMovieDropdown = false
        movieSearchResults = []
        characters = []
        selectedCharacter = nil
        showCharacterDropdown = false
    }
    
    func selectCharacter(_ character: TvdbCharacterResult) {
        selectedCharacter = character
        showCharacterDropdown = false
    }
    
    private func loadCharacters(for media: TvdbMediaResult) async {
        isLoadingCharacters = true
        do {
            var typeParam = "movies"
            if let type = media.type?.lowercased() {
                typeParam = type == "series" ? "series" : "movies"
            }
            let results = try await tvdbService.getCharacters(type: typeParam, mediaId: media.id)
            characters = results
            showCharacterDropdown = !results.isEmpty
        } catch {
            errorMessage = error.localizedDescription
            characters = []
            showCharacterDropdown = false
        }
        isLoadingCharacters = false
    }
    
    var canCreate: Bool {
        selectedMovie != nil && selectedCharacter != nil && !isCreating
    }
    
    var heroImageUrl: String? {
        selectedCharacter?.image ?? selectedMovie?.poster
    }
    
    func createCharacter() async throws -> AiCharacter {
        guard let movie = selectedMovie else {
            throw NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Select a movie or series first"])
        }
        guard let character = selectedCharacter else {
            throw NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Select a character first"])
        }
        let name = character.name ?? "Unknown Character"
        
        isCreating = true
        errorMessage = nil
        defer { isCreating = false }
        
        let request = CreateAiCharacterRequest(
            name: name,
            sourceMedia: movie.name,
            tmdbId: 0,
            tvdbCharacterId: character.id,
            avatarSourceUrl: character.image,
            mediaType: movie.type
        )
        do {
            let character = try await aiService.createCharacter(request: request)
            return character
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }
}
