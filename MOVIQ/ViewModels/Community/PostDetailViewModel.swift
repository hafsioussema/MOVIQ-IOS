import SwiftUI

class PostDetailViewModel: ObservableObject {
    @Published var post: Post
    @Published var comments: [Comment] = []
    @Published var commentText: String = ""
    @Published var isLiked: Bool = false
    @Published var likeCount: Int
    @Published var isLoading: Bool = false
    @Published var isLoadingComments: Bool = false
    @Published var error: String? = nil
    
    init(post: Post) {
        self.post = post
        self.likeCount = post.likesCount
        self.isLiked = post.isLiked == true
        
        Task {
            await loadComments()
        }
    }
    
    @MainActor
    func loadComments() async {
        isLoadingComments = true
        
        do {
            let response = try await FeedService.shared.getComments(postId: post.id, limit: 20)
            comments = response.data
        } catch {
            self.error = error.localizedDescription
            print("Error loading comments: \(error)")
        }
        
        isLoadingComments = false
    }
    
    @MainActor
    func toggleLike() async {
        let wasLiked = isLiked
        
        isLiked.toggle()
        likeCount += isLiked ? 1 : -1
        
        do {
            if wasLiked {
                try await FeedService.shared.unlikePost(id: post.id)
            } else {
                try await FeedService.shared.likePost(id: post.id)
            }
        } catch {
            isLiked = wasLiked
            likeCount += wasLiked ? 1 : -1
            self.error = error.localizedDescription
        }
    }
    
    @MainActor
    func addComment(_ text: String) async {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        isLoading = true
        
        do {
            let newComment = try await FeedService.shared.createComment(postId: post.id, content: text)
            comments.insert(newComment, at: 0)
            post.commentsCount += 1
            commentText = ""
        } catch {
            self.error = error.localizedDescription
        }
        
        isLoading = false
    }
    
    @MainActor
    func toggleCommentLike(commentId: String) async {
        guard let index = comments.firstIndex(where: { $0.id == commentId }) else { return }
        
        let wasLiked = comments[index].isLiked == true
        
        comments[index].isLiked = !wasLiked
        comments[index].likesCount += wasLiked ? -1 : 1
        
        do {
            if wasLiked {
                try await FeedService.shared.unlikeComment(commentId: commentId)
            } else {
                try await FeedService.shared.likeComment(commentId: commentId)
            }
        } catch {
            comments[index].isLiked = wasLiked
            comments[index].likesCount += wasLiked ? 1 : -1
            self.error = error.localizedDescription
        }
    }
    
    @MainActor
    func deleteComment(commentId: String) async {
        do {
            try await FeedService.shared.deleteComment(commentId: commentId)
            comments.removeAll { $0.id == commentId }
            post.commentsCount -= 1
        } catch {
            self.error = error.localizedDescription
        }
    }
}
