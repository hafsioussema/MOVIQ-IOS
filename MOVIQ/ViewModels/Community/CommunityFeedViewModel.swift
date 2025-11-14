import SwiftUI
import Combine

class CommunityFeedViewModel: ObservableObject {
    @Published var posts: [PostModel] = []
    @Published var selectedFilter: FeedFilter = .trending
    @Published var searchText: String = ""
    @Published var moodFilter: Emotion? = nil
    @Published var showFilterMenu: Bool = false
    @Published var showCreatePost: Bool = false
    
    init() {
        self.posts = PostModel.mockPosts()
    }
    
    func addPost(_ post: PostModel) {
        posts.insert(post, at: 0)
    }
    
    func filteredPosts() -> [PostModel] {
        var filtered = posts
        
        // Apply mood filter if any
        if let mood = moodFilter {
            filtered = filtered.filter { $0.emotion == mood }
        }
        
        // Apply selected filter
        switch selectedFilter {
        case .trending:
            filtered = filtered.sorted { $0.isTrending && !$1.isTrending }
        case .mood:
            // Sort by emotion match
            break
        case .following:
            // Filter followed users (mock for now)
            break
        }
        
        return filtered
    }
}

enum FeedFilter: String, CaseIterable {
    case trending = "Trending"
    case mood = "Mood"
    case following = "Following"
    
    var icon: String {
        switch self {
        case .trending: return "flame.fill"
        case .mood: return "face.smiling"
        case .following: return "person.2.fill"
        }
    }
}
