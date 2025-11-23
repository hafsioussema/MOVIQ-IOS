import Foundation

struct YouTubeVideo: Identifiable, Codable {
    let id = UUID()
    let videoId: String
    let url: String
    let title: String
    let channelName: String
    let description: String
    
    enum CodingKeys: String, CodingKey {
        case videoId
        case url
        case title
        case channelName = "channel_name"
        case description
    }
    
    var embedURL: URL? {
        return URL(string: "https://www.youtube.com/embed/\(videoId)?rel=0&modestbranding=1&playsinline=1")
    }
    
    var thumbnailURL: URL? {
        return URL(string: "https://img.youtube.com/vi/\(videoId)/hqdefault.jpg")
    }
}

