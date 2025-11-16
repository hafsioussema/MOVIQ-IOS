//
//  FeedService.swift
//  MOVIQ
//
//  Created by Chkili Saif on 14/11/2025.
//

import Foundation

class FeedService {
    static let shared = FeedService()
    
    func getPosts(page: Int? = nil, limit: Int? = nil, cursor: String? = nil, mood: String? = nil, sortBy: String? = nil) async throws -> PostsResponse {
        guard let token = AuthService.shared.getToken() else {
            throw APIError.noData
        }
        
        var queryItems: [String] = []
        if let page = page {
            queryItems.append("page=\(page)")
        }
        if let limit = limit {
            queryItems.append("limit=\(limit)")
        }
        if let cursor = cursor {
            queryItems.append("cursor=\(cursor)")
        }
        if let mood = mood {
            queryItems.append("mood=\(mood)")
        }
        if let sortBy = sortBy {
            queryItems.append("sortBy=\(sortBy)")
        }
        
        let queryString = queryItems.isEmpty ? "" : "?" + queryItems.joined(separator: "&")
        
        let posts: PostsResponse = try await APIService.shared.makeRequest(
            endpoint: "/posts\(queryString)",
            method: "GET",
            headers: ["Authorization": "Bearer \(token)"]
        )
        return posts
    }
    
    func getPost(id: String) async throws -> Post {
        guard let token = AuthService.shared.getToken() else {
            throw APIError.noData
        }
        
        let post: Post = try await APIService.shared.makeRequest(
            endpoint: "/posts/\(id)",
            method: "GET",
            headers: ["Authorization": "Bearer \(token)"]
        )
        return post
    }
    
    func createPost(content: String, tmdbMovieId: Int? = nil, mood: String? = nil, tags: [String]? = nil, imageData: Data? = nil, fileName: String? = nil, mimeType: String? = nil) async throws -> Post {
        guard let token = AuthService.shared.getToken() else {
            throw APIError.noData
        }
        
        let boundary = UUID().uuidString
        var body = Data()
        
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"content\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(content)\r\n".data(using: .utf8)!)
        
        if let tmdbMovieId = tmdbMovieId {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"tmdb_movie_id\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(tmdbMovieId)\r\n".data(using: .utf8)!)
        }
        
        if let mood = mood {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"mood\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(mood)\r\n".data(using: .utf8)!)
        }
        
        if let tags = tags {
            for tag in tags {
                body.append("--\(boundary)\r\n".data(using: .utf8)!)
                body.append("Content-Disposition: form-data; name=\"tags\"\r\n\r\n".data(using: .utf8)!)
                body.append("\(tag)\r\n".data(using: .utf8)!)
            }
        }
        
        if let imageData = imageData, let fileName = fileName, let mimeType = mimeType {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(fileName)\"\r\n".data(using: .utf8)!)
            body.append("Content-Type: \(mimeType)\r\n\r\n".data(using: .utf8)!)
            body.append(imageData)
            body.append("\r\n".data(using: .utf8)!)
        }
        
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        guard let url = URL(string: APIService.shared.baseURL + "/posts") else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.httpBody = body
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.networkError(NSError(domain: "", code: -1))
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.httpError(httpResponse.statusCode)
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(Post.self, from: data)
    }
    
    func updatePost(id: String, content: String? = nil, mood: String? = nil, tags: [String]? = nil) async throws -> Post {
        guard let token = AuthService.shared.getToken() else {
            throw APIError.noData
        }
        
        let request = UpdatePostRequest(content: content, mood: mood, tags: tags)
        let jsonData = try JSONEncoder().encode(request)
        
        let post: Post = try await APIService.shared.makeRequest(
            endpoint: "/posts/\(id)",
            method: "PATCH",
            body: jsonData,
            headers: ["Authorization": "Bearer \(token)"]
        )
        return post
    }
    
    func deletePost(id: String) async throws {
        guard let token = AuthService.shared.getToken() else {
            throw APIError.noData
        }
        
        let _: LikeResponse = try await APIService.shared.makeRequest(
            endpoint: "/posts/\(id)",
            method: "DELETE",
            headers: ["Authorization": "Bearer \(token)"]
        )
    }
    
    func likePost(id: String) async throws {
        guard let token = AuthService.shared.getToken() else {
            throw APIError.noData
        }
        
        let _: LikeResponse = try await APIService.shared.makeRequest(
            endpoint: "/posts/\(id)/like",
            method: "POST",
            headers: ["Authorization": "Bearer \(token)"]
        )
    }
    
    func unlikePost(id: String) async throws {
        guard let token = AuthService.shared.getToken() else {
            throw APIError.noData
        }
        
        let _: LikeResponse = try await APIService.shared.makeRequest(
            endpoint: "/posts/\(id)/like",
            method: "DELETE",
            headers: ["Authorization": "Bearer \(token)"]
        )
    }
    
    func getComments(postId: String, page: Int? = nil, limit: Int? = nil, cursor: String? = nil) async throws -> CommentsResponse {
        guard let token = AuthService.shared.getToken() else {
            throw APIError.noData
        }
        
        var queryItems: [String] = []
        if let page = page {
            queryItems.append("page=\(page)")
        }
        if let limit = limit {
            queryItems.append("limit=\(limit)")
        }
        if let cursor = cursor {
            queryItems.append("cursor=\(cursor)")
        }
        
        let queryString = queryItems.isEmpty ? "" : "?" + queryItems.joined(separator: "&")
        
        let comments: CommentsResponse = try await APIService.shared.makeRequest(
            endpoint: "/posts/\(postId)/comments\(queryString)",
            method: "GET",
            headers: ["Authorization": "Bearer \(token)"]
        )
        return comments
    }
    
    func createComment(postId: String, content: String) async throws -> Comment {
        guard let token = AuthService.shared.getToken() else {
            throw APIError.noData
        }
        
        let request = CreateCommentRequest(content: content)
        let jsonData = try JSONEncoder().encode(request)
        
        let comment: Comment = try await APIService.shared.makeRequest(
            endpoint: "/posts/\(postId)/comments",
            method: "POST",
            body: jsonData,
            headers: ["Authorization": "Bearer \(token)"]
        )
        return comment
    }
    
    func updateComment(commentId: String, content: String) async throws -> Comment {
        guard let token = AuthService.shared.getToken() else {
            throw APIError.noData
        }
        
        let request = CreateCommentRequest(content: content)
        let jsonData = try JSONEncoder().encode(request)
        
        let comment: Comment = try await APIService.shared.makeRequest(
            endpoint: "/posts/comments/\(commentId)",
            method: "PATCH",
            body: jsonData,
            headers: ["Authorization": "Bearer \(token)"]
        )
        return comment
    }
    
    func deleteComment(commentId: String) async throws {
        guard let token = AuthService.shared.getToken() else {
            throw APIError.noData
        }
        
        let _: LikeResponse = try await APIService.shared.makeRequest(
            endpoint: "/posts/comments/\(commentId)",
            method: "DELETE",
            headers: ["Authorization": "Bearer \(token)"]
        )
    }
    
    func likeComment(commentId: String) async throws {
        guard let token = AuthService.shared.getToken() else {
            throw APIError.noData
        }
        
        let _: LikeResponse = try await APIService.shared.makeRequest(
            endpoint: "/posts/comments/\(commentId)/like",
            method: "POST",
            headers: ["Authorization": "Bearer \(token)"]
        )
    }
    
    func unlikeComment(commentId: String) async throws {
        guard let token = AuthService.shared.getToken() else {
            throw APIError.noData
        }
        
        let _: LikeResponse = try await APIService.shared.makeRequest(
            endpoint: "/posts/comments/\(commentId)/like",
            method: "DELETE",
            headers: ["Authorization": "Bearer \(token)"]
        )
    }
    
    func getReplies(commentId: String, page: Int? = nil, limit: Int? = nil) async throws -> RepliesResponse {
        guard let token = AuthService.shared.getToken() else {
            throw APIError.noData
        }
        
        var queryItems: [String] = []
        if let page = page {
            queryItems.append("page=\(page)")
        }
        if let limit = limit {
            queryItems.append("limit=\(limit)")
        }
        
        let queryString = queryItems.isEmpty ? "" : "?" + queryItems.joined(separator: "&")
        
        let replies: RepliesResponse = try await APIService.shared.makeRequest(
            endpoint: "/posts/comments/\(commentId)/replies\(queryString)",
            method: "GET",
            headers: ["Authorization": "Bearer \(token)"]
        )
        return replies
    }
    
    func createReply(commentId: String, content: String) async throws -> CommentReply {
        guard let token = AuthService.shared.getToken() else {
            throw APIError.noData
        }
        
        let request = CreateReplyRequest(content: content)
        let jsonData = try JSONEncoder().encode(request)
        
        let reply: CommentReply = try await APIService.shared.makeRequest(
            endpoint: "/posts/comments/\(commentId)/replies",
            method: "POST",
            body: jsonData,
            headers: ["Authorization": "Bearer \(token)"]
        )
        return reply
    }
    
    func updateReply(replyId: String, content: String) async throws -> CommentReply {
        guard let token = AuthService.shared.getToken() else {
            throw APIError.noData
        }
        
        let request = CreateReplyRequest(content: content)
        let jsonData = try JSONEncoder().encode(request)
        
        let reply: CommentReply = try await APIService.shared.makeRequest(
            endpoint: "/posts/replies/\(replyId)",
            method: "PATCH",
            body: jsonData,
            headers: ["Authorization": "Bearer \(token)"]
        )
        return reply
    }
    
    func deleteReply(replyId: String) async throws {
        guard let token = AuthService.shared.getToken() else {
            throw APIError.noData
        }
        
        let _: LikeResponse = try await APIService.shared.makeRequest(
            endpoint: "/posts/replies/\(replyId)",
            method: "DELETE",
            headers: ["Authorization": "Bearer \(token)"]
        )
    }
    
    func likeReply(replyId: String) async throws {
        guard let token = AuthService.shared.getToken() else {
            throw APIError.noData
        }
        
        let _: LikeResponse = try await APIService.shared.makeRequest(
            endpoint: "/posts/replies/\(replyId)/like",
            method: "POST",
            headers: ["Authorization": "Bearer \(token)"]
        )
    }
    
    func unlikeReply(replyId: String) async throws {
        guard let token = AuthService.shared.getToken() else {
            throw APIError.noData
        }
        
        let _: LikeResponse = try await APIService.shared.makeRequest(
            endpoint: "/posts/replies/\(replyId)/like",
            method: "DELETE",
            headers: ["Authorization": "Bearer \(token)"]
        )
    }
}
