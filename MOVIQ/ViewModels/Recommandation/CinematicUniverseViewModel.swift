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
    @Published var zoomLevel: CGFloat = 1.0
    @Published var panOffset: CGSize = .zero
    @Published var showFilters = false
    
    // MARK: - Filter State
    @Published var selectedGenres: Set<String> = []
    @Published var minRating: Double?
    @Published var yearRange: (min: Int?, max: Int?) = (nil, nil)
    
    // MARK: - Private Properties
    private let universeService = CinematicUniverseService.shared
    
    // MARK: - Load Universe by Production Company
    func loadUniverseByCompany(companyId: Int, limit: Int = 30) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let exploration = try await universeService.exploreByProductionCompany(companyId: companyId, limit: limit)
            productionCompanyExploration = exploration
            
            // Also load the full universe visualization
            let universe = try await universeService.getCinematicUniverse(companyId: companyId, limit: limit)
            self.universe = universe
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
        
        do {
            let exploration = try await universeService.exploreByWriter(writerId: writerId, limit: limit)
            writerExploration = exploration
            
            // Also load the full universe visualization
            let universe = try await universeService.getCinematicUniverse(writerId: writerId, limit: limit)
            self.universe = universe
        } catch {
            errorMessage = "Erreur lors du chargement: \(error.localizedDescription)"
            print("❌ Error loading universe by writer: \(error)")
        }
        
        isLoading = false
    }
    
    // MARK: - Find Cinematic Cousins
    func findCousins(movieId: String, limit: Int = 10) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let cousins = try await universeService.findCinematicCousins(movieId: movieId, limit: limit)
            cinematicCousins = cousins
        } catch {
            errorMessage = "Erreur lors de la recherche: \(error.localizedDescription)"
            print("❌ Error finding cousins: \(error)")
        }
        
        isLoading = false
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
        zoomLevel = 1.0
        panOffset = .zero
    }
    
    func setZoom(_ zoom: CGFloat) {
        zoomLevel = min(max(zoom, 0.5), 5.0)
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

