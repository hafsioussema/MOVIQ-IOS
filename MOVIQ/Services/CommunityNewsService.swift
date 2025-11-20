import Foundation

struct CommunityArticle: Identifiable, Codable {
    let id = UUID()
    let title: String
    let link: String
    let image: String
    
    enum CodingKeys: String, CodingKey {
        case title, link, image
    }
}

struct CommunityArticleDetail: Codable {
    let title: String
    let subheadline: String?
    let author: String?
    let publishDate: String?
    let content: String
}

class CommunityNewsService {
    static let shared = CommunityNewsService()
    
    private init() {}
    
    func fetchArticles() async throws -> [CommunityArticle] {
        let articles: [CommunityArticle] = try await APIService.shared.makeRequest(
            endpoint: "/community-scraping/articles",
            method: "GET"
        )
        return articles
    }
    
    func fetchArticleDetail(link: String) async throws -> CommunityArticleDetail? {
        let payload: [String: Any] = ["data": link]
        let body = try JSONSerialization.data(withJSONObject: payload)
        
        let details: [CommunityArticleDetail] = try await APIService.shared.makeRequest(
            endpoint: "/community-scraping/articles/details",
            method: "POST",
            body: body
        )
        return details.first
    }
}
