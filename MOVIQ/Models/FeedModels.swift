import Foundation
import SwiftUI

// MARK: - Feed Models

struct UserModel: Identifiable {
    let id: String
    let username: String
    let avatarURL: URL?
    let level: Int
    let followers: Int
}

enum MediaType {
    case image(URL?)
    case video(URL?)
}

enum Emotion: String, Codable {
    case happy, sad, neutral, thriller, excited, angry
    
    var color: Color {
        switch self {
        case .happy: return Color.yellow
        case .sad: return Color.blue
        case .neutral: return Color.gray
        case .thriller: return Color.purple
        case .excited: return Color.orange
        case .angry: return Color.red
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
}

struct CommentModel: Identifiable {
    let id: String
    let author: UserModel
    let content: String
    let timestamp: Date
}

struct PostModel: Identifiable {
    let id: String
    let author: UserModel
    let timestamp: Date
    let text: String
    let media: [MediaType]
    let movieLink: (posterURL: URL?, title: String, genre: String)?
    let emotion: Emotion?
    var likes: Int
    var comments: [CommentModel]
    var isWatchGroup: Bool
    var watchGroupInfo: WatchGroupInfo?
    var isTrending: Bool
    var badges: [String]
}

struct WatchGroupInfo {
    let posterURL: URL?
    let scheduledAt: Date
    let participants: [UserModel]
    let isUserJoined: Bool
}

// MARK: - Mock Data

extension UserModel {
    static let alice = UserModel(id: "u1", username: "Alice", avatarURL: nil, level: 5, followers: 120)
    static let bob = UserModel(id: "u2", username: "Bob", avatarURL: nil, level: 2, followers: 34)
    static let carla = UserModel(id: "u3", username: "Carla", avatarURL: nil, level: 10, followers: 980)
}

extension PostModel {
    static func mockPosts() -> [PostModel] {
        let c1 = CommentModel(id: "c1", author: UserModel.bob, content: "Loved the plot twist! 😱", timestamp: Date().addingTimeInterval(-3600))
        let c2 = CommentModel(id: "c2", author: UserModel.carla, content: "That soundtrack though...🔥", timestamp: Date().addingTimeInterval(-1800))
        let c3 = CommentModel(id: "c3", author: UserModel.alice, content: "Can we discuss scene 2 at 1:23?", timestamp: Date().addingTimeInterval(-600))
        
        let g1 = PostModel(
            id: "p1",
            author: UserModel.carla,
            timestamp: Date().addingTimeInterval(-7200),
            text: "Just finished watching " + "The Midnight Heist" + " — that ending hit hard. Any recs for similar thrillers?",
            media: [.image(nil)],
            movieLink: (nil, "The Midnight Heist", "Thriller"),
            emotion: .thriller,
            likes: 124,
            comments: [c1, c2, c3],
            isWatchGroup: false,
            watchGroupInfo: nil,
            isTrending: true,
            badges: ["Critic", "Top Fan"]
        )
        
        let g2 = PostModel(
            id: "p2",
            author: UserModel.alice,
            timestamp: Date().addingTimeInterval(-3600),
            text: "Hosting a watch party for " + "Old Ocean" + " this weekend. Join us!",
            media: [.image(nil)],
            movieLink: (nil, "Old Ocean", "Drama"),
            emotion: .sad,
            likes: 34,
            comments: [c3],
            isWatchGroup: true,
            watchGroupInfo: WatchGroupInfo(posterURL: nil, scheduledAt: Date().addingTimeInterval(3600*24), participants: [UserModel.bob, UserModel.carla], isUserJoined: false),
            isTrending: false,
            badges: ["Host"]
        )
        
        let g3 = PostModel(
            id: "p3",
            author: UserModel.bob,
            timestamp: Date().addingTimeInterval(-900),
            text: "Quick meme: when you spot a plot hole but still love the movie 😂",
            media: [],
            movieLink: nil,
            emotion: .happy,
            likes: 12,
            comments: [],
            isWatchGroup: false,
            watchGroupInfo: nil,
            isTrending: false,
            badges: []
        )
        
        return [g1, g2, g3]
    }
}
