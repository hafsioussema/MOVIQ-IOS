import Foundation

@MainActor
class CommunityArticleDetailViewModel: ObservableObject {
    @Published var detail: CommunityArticleDetail? = nil
    @Published var isLoading: Bool = false
    @Published var error: String? = nil
    
    private let service: CommunityNewsService
    
    init(service: CommunityNewsService = .shared) {
        self.service = service
    }
    
    func load(articleId: String) async {
        guard !isLoading else { return }
        isLoading = true
        error = nil
        
        do {
            detail = try await service.fetchArticleDetail(id: articleId)
        } catch {
            self.error = error.localizedDescription
        }
        
        isLoading = false
    }
}
