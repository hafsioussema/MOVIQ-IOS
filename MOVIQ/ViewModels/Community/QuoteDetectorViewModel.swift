import Foundation

@MainActor
class QuoteDetectorViewModel: ObservableObject {
    @Published var query: String = ""
    @Published var results: [SceneQuote] = []
    @Published var isLoading: Bool = false
    @Published var error: String? = nil
    
    private let service: CommunityNewsService
    
    init(service: CommunityNewsService = .shared) {
        self.service = service
    }
    
    func search() {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !isLoading else { return }
        
        Task {
            await performSearch(query: trimmed)
        }
    }

    func searchWithAudio(fileURL: URL) {
        guard !isLoading else { return }
        Task {
            await performSearchWithAudio(fileURL: fileURL)
        }
    }
    
    private func performSearchWithAudio(fileURL: URL) async {
        isLoading = true
        error = nil
        
        do {
            let items = try await service.fetchSceneQuotesFromAudio(fileURL: fileURL)
            results = items
        } catch {
            results = []
            self.error = "Could not find any quotes. Please check your connection and try again."
            print("Search error: \(error)")
        }
        
        isLoading = false
    }
    
    private func performSearch(query: String) async {
        isLoading = true
        error = nil
        
        do {
            let items = try await service.fetchSceneQuotes(query: query)
            results = items
        } catch {
            results = []
            self.error = "Search failed. Please try again."
            print("Search error: \(error)")
        }
        
        isLoading = false
    }
}
