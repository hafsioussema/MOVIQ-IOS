import Foundation
import SwiftUI

enum Mood: String, Codable, CaseIterable {
    case happy, sad, neutral, thriller, excited, angry
    
    var color: Color {
        switch self {
        case .happy: return .yellow
        case .sad: return .blue
        case .neutral: return .gray
        case .thriller: return .purple
        case .excited: return .orange
        case .angry: return .red
        }
    }
    
    var emoji: String {
        switch self {
        case .happy: return "😊"
        case .sad: return "😢"
        case .neutral: return "😐"
        case .thriller: return "😱"
        case .excited: return "🤩"
        case .angry: return "😠"
        }
    }
    
    var icon: String {
        switch self {
        case .happy: return "face.smiling.fill"
        case .sad: return "cloud.rain.fill"
        case .neutral: return "face.dashed.fill"
        case .thriller: return "bolt.fill"
        case .excited: return "star.fill"
        case .angry: return "flame.fill"
        }
    }
}

enum MediaType: String, Codable {
    case image, video, gif
}

struct MovieData: Codable {
    let title: String
    let poster: String?
    let genres: [String]
    let releaseDate: String?
    let rating: Double?
}

struct Post: Identifiable, Codable {
    let id: String
    let user: UserProfile
    let tmdbMovieId: Int?
    let movieData: MovieData?
    let content: String
    let mood: Mood?
    let tags: [String]?
    var likesCount: Int
    var commentsCount: Int
    let mediaUrl: String?
    let mediaType: MediaType?
    let createdAt: Date
    let updatedAt: Date
    var isLiked: Bool?
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case user
        case tmdbMovieId = "tmdb_movie_id"
        case movieData = "movie_data"
        case content
        case mood
        case tags
        case likesCount = "likes_count"
        case commentsCount = "comments_count"
        case mediaUrl = "media_url"
        case mediaType = "media_type"
        case createdAt
        case updatedAt
        case isLiked = "isLikedByCurrentUser"
    }
    
    var mediaURL: URL? {
        guard let mediaUrl = mediaUrl else { return nil }
        return URL(string: APIService.shared.baseURL + mediaUrl)
    }
    
    var parsedTags: [String] {
        tags.flatMap { $0.split(separator: ",").map(String.init) }!
    }
}

struct Comment: Identifiable, Codable {
    let id: String
    let user: UserProfile
    let post: String
    let content: String
    var likesCount: Int
    var repliesCount: Int
    let createdAt: Date
    let updatedAt: Date
    var isLiked: Bool?
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case user
        case post
        case content
        case likesCount = "likes_count"
        case repliesCount = "replies_count"
        case createdAt
        case updatedAt
        case isLiked = "isLikedByCurrentUser"
    }
}

struct CommentReply: Identifiable, Codable {
    let id: String
    let user: UserProfile
    let comment: String
    let post: String
    let content: String
    var likesCount: Int
    let createdAt: Date
    let updatedAt: Date
    var isLiked: Bool?
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case user
        case comment
        case post
        case content
        case likesCount = "likes_count"
        case createdAt
        case updatedAt
        case isLiked = "isLikedByCurrentUser"
    }
}

struct PostsResponse: Codable {
    let data: [Post]
    let nextCursor: String?
    let hasMore: Bool?
    let total: Int?
    let page: Int?
    let limit: Int?
    let totalPages: Int?
}

struct CommentsResponse: Codable {
    let data: [Comment]
    let nextCursor: String?
    let hasMore: Bool?
    let total: Int?
    let page: Int?
    let limit: Int?
    let totalPages: Int?
}

struct RepliesResponse: Codable {
    let data: [CommentReply]
    let nextCursor: String?
    let hasMore: Bool?
    let total: Int?
    let page: Int?
    let limit: Int?
    let totalPages: Int?
}

struct CreatePostRequest: Codable {
    let content: String
    let tmdbMovieId: Int?
    let mood: String?
    let tags: [String]?
    
    enum CodingKeys: String, CodingKey {
        case content
        case tmdbMovieId = "tmdb_movie_id"
        case mood
        case tags
    }
}

struct UpdatePostRequest: Codable {
    let content: String?
    let mood: String?
    let tags: [String]?
}

struct CreateCommentRequest: Codable {
    let content: String
}

struct CreateReplyRequest: Codable {
    let content: String
}

struct LikeResponse: Codable {
    let message: String?
}

extension JSONDecoder {
    static var apiDecoder: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}

extension UserProfile {
    static let mock1 = UserProfile(id: "1", username: "ChkiliSaif88", avatar: "avatar1.jpg")
    static let mock2 = UserProfile(id: "2", username: "jane_doe", avatar: "avatar2.jpg")
    static let mock3 = UserProfile(id: "3", username: "alex_smith", avatar: "avatar3.jpg")
}

extension Post {
    static let mock = Post(
        id: "1",
        user: .mock1,
        tmdbMovieId: 550,
        movieData: MovieData(
            title: "Fight Club",
            poster: "https://image.tmdb.org/t/p/w500/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg",
            genres: ["Drama", "Thriller"],
            releaseDate: "1999-10-15",
            rating: 8.4
        ),
        content: "Just watched an amazing movie!",
        mood: .happy,
        tags: ["action", "thriller"],
        likesCount: 42,
        commentsCount: 8,
        mediaUrl: "/uploads/posts/image.jpg",
        mediaType: .image,
        createdAt: Date(),
        updatedAt: Date(),
        isLiked: false
    )
}

extension Comment {
    static let mock = Comment(
        id: "1",
        user: .mock2,
        post: "1",
        content: "Great post! I loved this movie too!",
        likesCount: 5,
        repliesCount: 3,
        createdAt: Date(),
        updatedAt: Date(),
        isLiked: false
    )
}

extension CommentReply {
    static let mock = CommentReply(
        id: "1",
        user: .mock3,
        comment: "1",
        post: "1",
        content: "I totally agree with your comment!",
        likesCount: 2,
        createdAt: Date(),
        updatedAt: Date(),
        isLiked: false
    )
}
