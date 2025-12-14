import Foundation

struct CommunityArticle: Identifiable, Codable {
    let id: String
    let title: String
    let link: String
    let image: String?
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case title, link, image
    }
}

struct CommunityArticleDetail: Codable {
    let title: String
    let subheadline: String?
    let author: String?
    let authorAvatar: String?
    let publishDate: String?
    let publishDateFormatted: String?
    let content: String
    let contentImages: [String]
}

struct SceneQuote: Identifiable {
    let id = UUID()
    let videoUrl: String
    let timestamp: String
    let title: String
    let thumbnailUrl: String?
    let confidence: Double
    let reasoning: String?
    let isWinner: Bool
}

private struct QuoteSearchItemDTO: Codable {
    let videoUrl: String
    let timestamp: String
    let title: String
    let thumbnailUrl: String?
    let confidence: Double
    let reasoning: String?
}

private struct QuoteSearchResponseDTO: Codable {
    let winner: QuoteSearchItemDTO
    let others: [QuoteSearchItemDTO]
}

class CommunityNewsService {
    static let shared = CommunityNewsService()
    
    private init() {}
    
    func fetchArticles() async throws -> [CommunityArticle] {
        let articles: [CommunityArticle] = try await APIService.shared.makeRequest(
            endpoint: "/community-scraping/articles",
            method: "GET"
        )
        return articles.map { article in
            var mutableArticle = article
            if let img = article.image {
                mutableArticle = CommunityArticle(
                    id: article.id,
                    title: article.title,
                    link: article.link,
                    image: resolveImageUrl(path: img)
                )
            }
            return mutableArticle
        }
    }
    
    func fetchArticleDetail(id: String) async throws -> CommunityArticleDetail? {
        let response: ArticleDetailResponseDTO = try await APIService.shared.makeRequest(
            endpoint: "/community-scraping/articles/\(id)",
            method: "GET"
        )
        
        return CommunityArticleDetail(
            title: response.title,
            subheadline: nil,
            author: response.details.author?.name,
            authorAvatar: resolveImageUrl(path: response.details.author?.avatar),
            publishDate: response.publishedAt,
            publishDateFormatted: response.publishedAt?.components(separatedBy: "T").first,
            content: response.details.content.text,
            contentImages: response.details.media.contentImages.compactMap { resolveImageUrl(path: $0) }
        )
    }
    
    private func resolveImageUrl(path: String?) -> String? {
        guard let path = path else { return nil }
        if path.hasPrefix("http") { return path }
        if path.hasPrefix("/") { return APIService.shared.baseURL + path }
        return path
    }

    // MARK: - DTOs
    // The API now returns the article object directly (which matches ArticleDetailResponseDTO structure here)
    // Structure: { _id, title, publishedAt, details: { content, author, media } }
    private struct ArticleDetailResponseDTO: Codable {
        let title: String
        let publishedAt: String?
        let details: ArticleDetailsDTO
    }

    private struct ArticleDetailsDTO: Codable {
        let content: ContentDTO
        let author: AuthorDTO?
        let media: MediaDTO
    }

    private struct AuthorDTO: Codable {
        let name: String?
        let avatar: String?
    }

    private struct ContentDTO: Codable {
        let text: String
    }
    
    private struct MediaDTO: Codable {
        let contentImages: [String]
    }

    func fetchSceneQuotes(query: String) async throws -> [SceneQuote] {
        let payload: [String: Any] = ["input": query]
        let body = try JSONSerialization.data(withJSONObject: payload)
        
        let response: QuoteSearchResponseDTO = try await APIService.shared.makeRequest(
            endpoint: "/community-scraping/quotes/scene",
            method: "POST",
            body: body
        )
        return mapQuoteResponse(response)
    }

    func fetchSceneQuotesFromAudio(fileURL: URL) async throws -> [SceneQuote] {
        guard let url = URL(string: APIService.shared.baseURL + "/community-scraping/quotes/scene") else {
            throw APIError.invalidURL
        }

        let boundary = "Boundary-\(UUID().uuidString)"
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        if let token = AuthService.shared.getToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let lineBreak = "\r\n"
        var body = Data()

        let filename = fileURL.lastPathComponent
        let fileData = try Data(contentsOf: fileURL)

        body.append("--\(boundary)\(lineBreak)".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"input\"; filename=\"\(filename)\"\(lineBreak)".data(using: .utf8)!)
        body.append("Content-Type: audio/m4a\(lineBreak)\(lineBreak)".data(using: .utf8)!)
        body.append(fileData)
        body.append(lineBreak.data(using: .utf8)!)
        body.append("--\(boundary)--\(lineBreak)".data(using: .utf8)!)

        request.httpBody = body

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
            throw APIError.httpError((response as? HTTPURLResponse)?.statusCode ?? -1)
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let dto = try decoder.decode(QuoteSearchResponseDTO.self, from: data)
        return mapQuoteResponse(dto)
    }

    private func mapQuoteResponse(_ response: QuoteSearchResponseDTO) -> [SceneQuote] {
        let winner = SceneQuote(
            videoUrl: response.winner.videoUrl,
            timestamp: response.winner.timestamp,
            title: response.winner.title,
            thumbnailUrl: response.winner.thumbnailUrl,
            confidence: response.winner.confidence,
            reasoning: response.winner.reasoning,
            isWinner: true
        )

        let others = response.others.map { item in
            SceneQuote(
                videoUrl: item.videoUrl,
                timestamp: item.timestamp,
                title: item.title,
                thumbnailUrl: item.thumbnailUrl,
                confidence: item.confidence,
                reasoning: item.reasoning,
                isWinner: false
            )
        }

        return [winner] + others
    }
}
