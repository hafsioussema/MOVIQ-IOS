import Foundation
import SwiftUI

@MainActor
class CinematicUniverseViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var universe: CinematicUniverse?
    @Published var productionCompanyExploration: ProductionCompanyExploration?
    @Published var writerExploration: WriterExploration?
    @Published var cinematicCousins: CinematicCousins?
    
    @Published var selectedNode: UniverseNode?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // MARK: - View State
    @Published var zoomLevel: CGFloat = 0.7 // Zoom très proche comme demandé
    @Published var panOffset: CGSize = .zero
    @Published var showFilters = false


    
    // MARK: - Filter State
    @Published var selectedGenres: Set<String> = []
    @Published var minRating: Double?
    @Published var yearRange: (min: Int?, max: Int?) = (nil, nil)
    
    // MARK: - Private Properties
    private let universeService = CinematicUniverseService.shared
    
    // MARK: - Universe Type Tracking
    @Published var universeType: String? // "company", "writer", or "cousins"
    
    // MARK: - Load Universe by Production Company
    func loadUniverseByCompany(companyId: Int, limit: Int = 30) async {
        isLoading = true
        errorMessage = nil
        universeType = "company"
        
        do {
            let exploration = try await universeService.exploreByProductionCompany(companyId: companyId, limit: limit)
            productionCompanyExploration = exploration
            
            // Also load the full universe visualization
            let universe = try await universeService.getCinematicUniverse(companyId: companyId, limit: limit)
            self.universe = universe
            self.zoomLevel = 0.7 // Consistent zoom level
            self.panOffset = .zero
        } catch {
            errorMessage = "Erreur lors du chargement: \(error.localizedDescription)"
            print("❌ Error loading universe by company: \(error)")
        }
        
        isLoading = false
    }
    
    // MARK: - Load Universe by Writer
    func loadUniverseByWriter(writerId: Int, limit: Int = 30) async {
        isLoading = true
        errorMessage = nil
        universeType = "writer"
        
        do {
            let exploration = try await universeService.exploreByWriter(writerId: writerId, limit: limit)
            writerExploration = exploration
            
            // Also load the full universe visualization
            let universe = try await universeService.getCinematicUniverse(writerId: writerId, limit: limit)
            self.universe = universe
            self.zoomLevel = 0.7 // Consistent zoom level
            self.panOffset = .zero
        } catch {
            errorMessage = "Erreur lors du chargement: \(error.localizedDescription)"
            print("❌ Error loading universe by writer: \(error)")
        }
        
        isLoading = false
    }
    
    // MARK: - Load Cousins Universe (Navigation)
    func loadCousinsUniverse() async {
        guard let cousins = cinematicCousins else { return }
        
        isLoading = true
        errorMessage = nil
        universeType = "cousins"
        
        // Use existing data
        let universe = convertCousinsToUniverse(cousins: cousins)
        self.universe = universe
        self.zoomLevel = 0.7
        self.panOffset = .zero
        
        isLoading = false
    }
    
    // MARK: - Find Cinematic Cousins
    func findCousins(movieId: String, limit: Int = 10) async {
        isLoading = true
        errorMessage = nil
        universeType = "cousins"
        
        do {
            let cousins = try await universeService.findCinematicCousins(movieId: movieId, limit: limit)
            cinematicCousins = cousins
            
            // Convert cousins to universe for visualization
            let universe = convertCousinsToUniverse(cousins: cousins)
            self.universe = universe
            self.zoomLevel = 0.7 // Consistent zoom level
        } catch {
            errorMessage = "Erreur lors de la recherche: \(error.localizedDescription)"
            print("❌ Error finding cousins: \(error)")
        }
        
        isLoading = false
    }
    
    // MARK: - Convert Cousins to Universe
    private func convertCousinsToUniverse(cousins: CinematicCousins) -> CinematicUniverse {
        let allMovies = [cousins.sourceMovie] + cousins.cousins
        var nodes: [UniverseNode] = []
        
        // Source movie at center
        let sourceYear: Int? = {
            guard let releaseDate = cousins.sourceMovie.releaseDate,
                  let year = Int(String(releaseDate.prefix(4))) else {
                return nil
            }
            return year
        }()
        nodes.append(
            UniverseNode(
                id: cousins.sourceMovie.id,
                title: cousins.sourceMovie.title,
                x: 0.0,
                y: 0.0,
                size: 50.0, // Larger size for source
                rating: cousins.sourceMovie.rating,
                posterUrl: cousins.sourceMovie.posterUrl,
                releaseDate: cousins.sourceMovie.releaseDate,
                genres: cousins.sourceMovie.genre,
                year: sourceYear
            )
        )
        
        // Cousins arranged in a circle around the source
        let radius = 200.0 // Increased radius for better spacing
        let angleStep = 2 * Double.pi / Double(cousins.cousins.count)
        
        for (index, movie) in cousins.cousins.enumerated() {
            let angle = Double(index) * angleStep
            let x = radius * cos(angle)
            let y = radius * sin(angle)
            let year: Int? = {
                guard let releaseDate = movie.releaseDate else {
                    return nil
                }
                let yearString = String(releaseDate.prefix(4))
                return Int(yearString)
            }()
            
            nodes.append(
                UniverseNode(
                    id: movie.id,
                    title: movie.title,
                    x: x,
                    y: y,
                    size: 35.0, // Increased size for cousins
                    rating: movie.rating,
                    posterUrl: movie.posterUrl,
                    releaseDate: movie.releaseDate,
                    genres: movie.genre,
                    year: year
                )
            )
        }
        
        // Create links from source to each cousin
        let links = cousins.cousins.map { cousin in
            let sharedGenres = Set(cousins.sourceMovie.genre).intersection(Set(cousin.genre))
            return UniverseLink(
                source: cousins.sourceMovie.id,
                target: cousin.id,
                type: "cousin",
                strength: 0.8, // Strong connection
                sharedGenres: Array(sharedGenres)
            )
        }
        
        // Calculate stats
        let ratings = allMovies.compactMap { $0.rating }
        let averageRating = ratings.isEmpty ? 0.0 : ratings.reduce(0, +) / Double(ratings.count)
        let years = allMovies.compactMap { movie -> Int? in
            guard let releaseDate = movie.releaseDate else {
                return nil
            }
            let yearString = String(releaseDate.prefix(4))
            return Int(yearString)
        }
        let minYear = years.min() ?? 2000
        let maxYear = years.max() ?? 2024
        
        let stats = UniverseStats(
            totalMovies: allMovies.count,
            averageRating: averageRating,
            yearRange: YearRange(min: minYear, max: maxYear)
        )
        
        // Create clusters based on genres
        var genreMap: [String: [String]] = [:]
        for movie in allMovies {
            for genre in movie.genre {
                if genreMap[genre] == nil {
                    genreMap[genre] = []
                }
                genreMap[genre]?.append(movie.id)
            }
        }
        
        let clusters = genreMap.map { (genre, movieIds) in
            UniverseCluster(
                genre: genre,
                movieIds: Array(Set(movieIds)), // Remove duplicates
                size: movieIds.count
            )
        }
        
        return CinematicUniverse(
            nodes: nodes,
            links: links,
            clusters: clusters,
            stats: stats
        )
    }
    
    // MARK: - Node Selection
    func selectNode(nodeId: String) {
        selectedNode = universe?.nodes.first { $0.id == nodeId }
    }
    
    func clearSelection() {
        selectedNode = nil
    }
    
    // MARK: - Zoom Controls
    func zoomIn() {
        zoomLevel = min(zoomLevel * 1.2, 5.0)
    }
    
    func zoomOut() {
        zoomLevel = max(zoomLevel / 1.2, 0.5)
    }
    
    func resetZoom() {
        zoomLevel = 0.7 // Reset à un zoom très proche
        panOffset = .zero
    }
    
    func setZoom(_ zoom: CGFloat) {
        zoomLevel = min(max(zoom, 0.5), 8.0) // Augmenté la limite max pour permettre plus de zoom
    }
    
    // MARK: - Pan Controls
    func pan(_ offset: CGSize) {
        panOffset = offset
    }
    
    func resetPan() {
        panOffset = .zero
    }
    
    // MARK: - Filter Controls
    func toggleFilters() {
        showFilters.toggle()
    }
    
    func setSelectedGenres(_ genres: Set<String>) {
        selectedGenres = genres
    }
    
    func setMinRating(_ rating: Double?) {
        minRating = rating
    }
    
    func setYearRange(min: Int?, max: Int?) {
        yearRange = (min, max)
    }
    
    func clearFilters() {
        selectedGenres = []
        minRating = nil
        yearRange = (nil, nil)
    }
    
    // MARK: - Get Filtered Nodes
    var filteredNodes: [UniverseNode] {
        guard let universe = universe else { return [] }
        var nodes = universe.nodes
        
        // Filter by genres
        if !selectedGenres.isEmpty {
            nodes = nodes.filter { node in
                !Set(node.genres).isDisjoint(with: selectedGenres)
            }
        }
        
        // Filter by rating
        if let minRating = minRating {
            nodes = nodes.filter { node in
                (node.rating ?? 0.0) >= minRating
            }
        }
        
        // Filter by year range
        if let minYear = yearRange.min {
            nodes = nodes.filter { node in
                (node.year ?? 0) >= minYear
            }
        }
        if let maxYear = yearRange.max {
            nodes = nodes.filter { node in
                (node.year ?? 0) <= maxYear
            }
        }
        
        return nodes
    }
    
    // MARK: - Get Available Genres
    var availableGenres: Set<String> {
        return Set(universe?.nodes.flatMap { $0.genres } ?? [])
    }
    
    // MARK: - Get Year Range from Universe
    var universeYearRange: (min: Int, max: Int) {
        if let stats = universe?.stats {
            return (stats.yearRange.min, stats.yearRange.max)
        }
        return (2000, 2024)
    }
}

