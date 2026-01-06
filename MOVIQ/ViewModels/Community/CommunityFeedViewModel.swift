import SwiftUI
import Combine

class CommunityFeedViewModel: ObservableObject {
    @Published var posts: [Post] = []
    @Published var selectedFilter: FeedFilter = .trending
    @Published var searchText: String = ""
    @Published var moodFilter: Mood? = nil
    @Published var showFilterMenu: Bool = false
    @Published var showCreatePost: Bool = false
    @Published var isLoading: Bool = false
    @Published var error: String? = nil
    @Published var nextCursor: String? = nil
    @Published var hasMore: Bool = true
    
    // Scroll control
    @Published var shouldScrollToTop: Bool = false
    
    init() {
        Task {
            await loadPosts()
        }
    }
    
    @MainActor
    func loadPosts(cursor: String? = nil) async {
        guard !isLoading else { return }
        isLoading = true
        error = nil
        
        print("🔄 Loading posts... (cursor: \(cursor ?? "nil"))")
        
        // Determine API parameters based on selected filter
        let mood = (selectedFilter == .mood && moodFilter != nil) ? moodFilter?.rawValue : nil
        let sortBy = (selectedFilter == .trending) ? "trending" : nil
        
        do {
            let response = try await FeedService.shared.getPosts(
                limit: 3,
                cursor: cursor,
                mood: mood,
                sortBy: sortBy
            )
            
            print("✅ Loaded \(response.data.count) posts")
            
            if cursor == nil {
                posts = response.data
            } else {
                posts.append(contentsOf: response.data)
            }
            
            print("📊 Total posts in feed: \(posts.count)")
            
            nextCursor = response.nextCursor
            hasMore = response.hasMore ?? false
        } catch {
            self.error = error.localizedDescription
            print("❌ Error loading posts: \(error)")
            if let apiError = error as? APIError {
                switch apiError {
                case .decodingError:
                    print("❌ Decoding error - check date format or model mismatch")
                case .httpError(let code):
                    print("❌ HTTP error: \(code)")
                case .networkError(let err):
                    print("❌ Network error: \(err)")
                default:
                    print("❌ API error: \(apiError)")
                }
            }
        }
        
        isLoading = false
    }
    
    @MainActor
    func refreshPosts() async {
        nextCursor = nil
        hasMore = true
        await loadPosts()
    }
    
    @MainActor
    func loadMoreIfNeeded(currentPost: Post) async {
        guard hasMore,
              !isLoading,
              let lastPost = posts.last,
              lastPost.id == currentPost.id else {
            return
        }
        
        await loadPosts(cursor: nextCursor)
    }
    
    @MainActor
    func toggleLike(postId: String) async {
        guard let index = posts.firstIndex(where: { $0.id == postId }) else { return }
        
        let wasLiked = posts[index].isLiked ?? false
        
        posts[index].isLiked = !wasLiked
        posts[index].likesCount += wasLiked ? -1 : 1
        
        do {
            if wasLiked {
                try await FeedService.shared.unlikePost(id: postId)
            } else {
                try await FeedService.shared.likePost(id: postId)
            }
        } catch {
            posts[index].isLiked = wasLiked
            posts[index].likesCount += wasLiked ? 1 : -1
            self.error = error.localizedDescription
        }
    }
    
    @MainActor
    func toggleLike(for post: Post) async {
        await toggleLike(postId: post.id)
    }
    
    func addPost(_ post: Post) {
        posts.insert(post, at: 0)
    }
    
    func filteredPosts() -> [Post] {
        // Apply local search filtering only (if implemented)
        var filtered = posts
        
        // No sorting or mood filtering here - it's all done by the backend now
        if !searchText.isEmpty {
            filtered = filtered.filter { post in
                post.content.localizedCaseInsensitiveContains(searchText) ||
                post.user.username?.localizedCaseInsensitiveContains(searchText) ?? false ||
                ((post.tags?.contains { $0.localizedCaseInsensitiveContains(searchText) }) != nil)
            }
        }
        
        return filtered
    }
    
    @MainActor
    func onFilterChanged(_ filter: FeedFilter) async {
        guard selectedFilter != filter else { return }
        selectedFilter = filter
        nextCursor = nil
        hasMore = true
        shouldScrollToTop = true // Trigger scroll to top
        await loadPosts()
    }
    
    @MainActor
    func onMoodChanged(_ mood: Mood?) async {
        guard moodFilter != mood else { return }
        moodFilter = mood
        selectedFilter = .mood
        nextCursor = nil
        hasMore = true
        shouldScrollToTop = true // Trigger scroll to top
        await loadPosts()
    }
    
    func resetScrollToTop() {
        shouldScrollToTop = false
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
