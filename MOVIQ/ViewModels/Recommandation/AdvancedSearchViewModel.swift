import Foundation
import Combine

@MainActor
class AdvancedSearchViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var searchQuery: String = ""
    @Published var searchResults: [Movie] = []
    @Published var totalResults: Int = 0
    @Published var currentPage: Int = 1
    @Published var totalPages: Int = 0
    @Published var hasMorePages: Bool = false
    
    @Published var isSearching: Bool = false
    @Published var isLoadingMore: Bool = false
    
    @Published var suggestions: [SearchSuggestion] = []
    @Published var showSuggestions: Bool = false
    
    @Published var filters: AdvancedSearchRequest = AdvancedSearchRequest()
    @Published var activeFiltersCount: Int = 0
    
    @Published var errorMessage: String?
    
    // MARK: - Private Properties
    private let recommendationService = RecommendationService.shared
    private var cancellables = Set<AnyCancellable>()
    private var searchTask: Task<Void, Never>?
    private var suggestionsTask: Task<Void, Never>?
    
    // MARK: - Update Search Query
    func updateSearchQuery(_ query: String) {
        searchQuery = query
        showSuggestions = !query.isEmpty
        
        // Cancel previous task
        suggestionsTask?.cancel()
        
        // Debounce suggestions
        suggestionsTask = Task {
            try? await Task.sleep(nanoseconds: 300_000_000) // 300ms
            guard !Task.isCancelled else { return }
            
            if query.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2 {
                await fetchSuggestions(query)
            } else {
                suggestions = []
            }
        }
    }
    
    // MARK: - Fetch Suggestions
    private func fetchSuggestions(_ query: String) async {
        do {
            let results = try await recommendationService.getSearchSuggestions(query: query, limit: 10)
            suggestions = results
        } catch {
            print("Error fetching suggestions: \(error)")
            suggestions = []
        }
    }
    
    // MARK: - Select Suggestion
    func selectSuggestion(_ suggestion: SearchSuggestion) {
        searchQuery = suggestion.title
        showSuggestions = false
        suggestions = []
        performSearch()
    }
    
    // MARK: - Update Filters
    func updateFilters(_ update: (AdvancedSearchRequest) -> AdvancedSearchRequest) {
        filters = update(filters)
        updateActiveFiltersCount()
    }
    
    func setGenres(_ genres: [String]) {
        updateFilters { request in
            AdvancedSearchRequest(
                query: request.query,
                genres: genres.isEmpty ? nil : genres,
                actors: request.actors,
                director: request.director,
                yearFrom: request.yearFrom,
                yearTo: request.yearTo,
                minRating: request.minRating,
                maxRating: request.maxRating,
                minDuration: request.minDuration,
                maxDuration: request.maxDuration,
                countries: request.countries,
                languages: request.languages,
                availability: request.availability,
                minRottenTomatoesScore: request.minRottenTomatoesScore,
                sortBy: request.sortBy,
                sortOrder: request.sortOrder,
                page: request.page,
                limit: request.limit
            )
        }
    }
    
    func setActors(_ actors: [String]) {
        updateFilters { request in
            AdvancedSearchRequest(
                query: request.query,
                genres: request.genres,
                actors: actors.isEmpty ? nil : actors,
                director: request.director,
                yearFrom: request.yearFrom,
                yearTo: request.yearTo,
                minRating: request.minRating,
                maxRating: request.maxRating,
                minDuration: request.minDuration,
                maxDuration: request.maxDuration,
                countries: request.countries,
                languages: request.languages,
                availability: request.availability,
                minRottenTomatoesScore: request.minRottenTomatoesScore,
                sortBy: request.sortBy,
                sortOrder: request.sortOrder,
                page: request.page,
                limit: request.limit
            )
        }
    }
    
    func setDirector(_ director: String?) {
        updateFilters { request in
            AdvancedSearchRequest(
                query: request.query,
                genres: request.genres,
                actors: request.actors,
                director: director?.isEmpty == false ? director : nil,
                yearFrom: request.yearFrom,
                yearTo: request.yearTo,
                minRating: request.minRating,
                maxRating: request.maxRating,
                minDuration: request.minDuration,
                maxDuration: request.maxDuration,
                countries: request.countries,
                languages: request.languages,
                availability: request.availability,
                minRottenTomatoesScore: request.minRottenTomatoesScore,
                sortBy: request.sortBy,
                sortOrder: request.sortOrder,
                page: request.page,
                limit: request.limit
            )
        }
    }
    
    func setYearRange(from: Int?, to: Int?) {
        updateFilters { request in
            AdvancedSearchRequest(
                query: request.query,
                genres: request.genres,
                actors: request.actors,
                director: request.director,
                yearFrom: from,
                yearTo: to,
                minRating: request.minRating,
                maxRating: request.maxRating,
                minDuration: request.minDuration,
                maxDuration: request.maxDuration,
                countries: request.countries,
                languages: request.languages,
                availability: request.availability,
                minRottenTomatoesScore: request.minRottenTomatoesScore,
                sortBy: request.sortBy,
                sortOrder: request.sortOrder,
                page: request.page,
                limit: request.limit
            )
        }
    }
    
    func setRatingRange(min: Double?, max: Double?) {
        updateFilters { request in
            AdvancedSearchRequest(
                query: request.query,
                genres: request.genres,
                actors: request.actors,
                director: request.director,
                yearFrom: request.yearFrom,
                yearTo: request.yearTo,
                minRating: min,
                maxRating: max,
                minDuration: request.minDuration,
                maxDuration: request.maxDuration,
                countries: request.countries,
                languages: request.languages,
                availability: request.availability,
                minRottenTomatoesScore: request.minRottenTomatoesScore,
                sortBy: request.sortBy,
                sortOrder: request.sortOrder,
                page: request.page,
                limit: request.limit
            )
        }
    }
    
    func setSortBy(_ sortBy: String, sortOrder: String = "desc") {
        updateFilters { request in
            AdvancedSearchRequest(
                query: request.query,
                genres: request.genres,
                actors: request.actors,
                director: request.director,
                yearFrom: request.yearFrom,
                yearTo: request.yearTo,
                minRating: request.minRating,
                maxRating: request.maxRating,
                minDuration: request.minDuration,
                maxDuration: request.maxDuration,
                countries: request.countries,
                languages: request.languages,
                availability: request.availability,
                minRottenTomatoesScore: request.minRottenTomatoesScore,
                sortBy: sortBy,
                sortOrder: sortOrder,
                page: request.page,
                limit: request.limit
            )
        }
    }
    
    func clearFilters() {
        filters = AdvancedSearchRequest()
        updateActiveFiltersCount()
    }
    
    private func updateActiveFiltersCount() {
        var count = 0
        if let genres = filters.genres, !genres.isEmpty { count += 1 }
        if let actors = filters.actors, !actors.isEmpty { count += 1 }
        if filters.director != nil { count += 1 }
        if filters.yearFrom != nil || filters.yearTo != nil { count += 1 }
        if filters.minRating != nil || filters.maxRating != nil { count += 1 }
        if filters.minDuration != nil || filters.maxDuration != nil { count += 1 }
        if let countries = filters.countries, !countries.isEmpty { count += 1 }
        if let languages = filters.languages, !languages.isEmpty { count += 1 }
        if filters.availability != nil { count += 1 }
        if filters.minRottenTomatoesScore != nil { count += 1 }
        
        activeFiltersCount = count
    }
    
    // MARK: - Perform Search
    func performSearch() {
        searchTask?.cancel()
        
        searchTask = Task {
            isSearching = true
            errorMessage = nil
            currentPage = 1
            
            do {
                let request = AdvancedSearchRequest(
                    query: searchQuery.isEmpty ? nil : searchQuery,
                    genres: filters.genres,
                    actors: filters.actors,
                    director: filters.director,
                    yearFrom: filters.yearFrom,
                    yearTo: filters.yearTo,
                    minRating: filters.minRating,
                    maxRating: filters.maxRating,
                    minDuration: filters.minDuration,
                    maxDuration: filters.maxDuration,
                    countries: filters.countries,
                    languages: filters.languages,
                    availability: filters.availability,
                    minRottenTomatoesScore: filters.minRottenTomatoesScore,
                    sortBy: filters.sortBy,
                    sortOrder: filters.sortOrder,
                    page: 1,
                    limit: 20
                )
                
                let response = try await recommendationService.advancedSearch(request: request)
                
                searchResults = response.movies
                totalResults = response.total
                currentPage = response.page
                totalPages = response.totalPages
                hasMorePages = response.page < response.totalPages
            } catch {
                errorMessage = error.localizedDescription
                searchResults = []
                totalResults = 0
                totalPages = 0
                hasMorePages = false
            }
            
            isSearching = false
        }
    }
    
    // MARK: - Load More Results
    func loadMoreResults() {
        guard !isLoadingMore && hasMorePages else { return }
        
        Task {
            isLoadingMore = true
            errorMessage = nil
            
            do {
                let nextPage = currentPage + 1
                let request = AdvancedSearchRequest(
                    query: searchQuery.isEmpty ? nil : searchQuery,
                    genres: filters.genres,
                    actors: filters.actors,
                    director: filters.director,
                    yearFrom: filters.yearFrom,
                    yearTo: filters.yearTo,
                    minRating: filters.minRating,
                    maxRating: filters.maxRating,
                    minDuration: filters.minDuration,
                    maxDuration: filters.maxDuration,
                    countries: filters.countries,
                    languages: filters.languages,
                    availability: filters.availability,
                    minRottenTomatoesScore: filters.minRottenTomatoesScore,
                    sortBy: filters.sortBy,
                    sortOrder: filters.sortOrder,
                    page: nextPage,
                    limit: 20
                )
                
                let response = try await recommendationService.advancedSearch(request: request)
                
                searchResults.append(contentsOf: response.movies)
                currentPage = response.page
                totalPages = response.totalPages
                hasMorePages = response.page < response.totalPages
            } catch {
                errorMessage = error.localizedDescription
            }
            
            isLoadingMore = false
        }
    }
    
    // MARK: - Clear Search
    func clearSearch() {
        searchQuery = ""
        searchResults = []
        suggestions = []
        showSuggestions = false
        totalResults = 0
        currentPage = 1
        totalPages = 0
        hasMorePages = false
        errorMessage = nil
    }
    
    // MARK: - Hide Suggestions
    func hideSuggestions() {
        showSuggestions = false
    }
}

