import Foundation

@MainActor
class CommunityNewsViewModel: ObservableObject {
    enum Tab {
        case news
        case videoReviews
    }
    
    @Published var articles: [CommunityArticle] = []
    @Published var isLoading: Bool = false
    @Published var error: String? = nil
    @Published var selectedTab: Tab = .news
    
    private let service: CommunityNewsService
    
    init(service: CommunityNewsService = .shared) {
        self.service = service
    }
    
    func loadArticles() async {
        guard !isLoading else { return }
        isLoading = true
        error = nil
        
        do {
            articles = try await service.fetchArticles()
        } catch {
            self.error = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func selectTab(_ tab: Tab) {
        selectedTab = tab
    }
}
