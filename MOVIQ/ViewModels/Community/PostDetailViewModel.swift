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
    
    // Reply management
    @Published var replies: [String: [CommentReply]] = [:] // commentId -> [replies]
    @Published var replyText: String = ""
    @Published var activeReplyCommentId: String? = nil
    @Published var isLoadingReplies: [String: Bool] = [:]
    @Published var isAddingReply: Bool = false
    
    @Published var shouldScrollToNewComment: Bool = false
<<<<<<< HEAD
=======
    @Published var moderationError: String? = nil
>>>>>>> origin/main
    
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
    func deletePost() async throws {
        try await FeedService.shared.deletePost(id: post.id)
    }
    
    @MainActor
    func updatePost(content: String) async {
        do {
            let updatedPost = try await FeedService.shared.updatePost(
                id: post.id,
                content: content,
                mood: nil,
                tags: []
            )
            post = updatedPost
        } catch {
            self.error = error.localizedDescription
            print("Error updating post: \(error)")
        }
    }
    
    @MainActor
    func addComment(_ text: String) async {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
<<<<<<< HEAD
        isLoading = true
=======
        // Check content moderation
        do {
            let isSafe = try await ModerationService.shared.checkContent(text)
            if !isSafe {
                moderationError = "Your comment contains inappropriate content and cannot be posted"
                return
            }
        } catch {
            print("Moderation check failed: \(error)")
            return
        }
        
        isLoading = true
        moderationError = nil
>>>>>>> origin/main
        
        do {
            let newComment = try await FeedService.shared.createComment(postId: post.id, content: text)
            comments.insert(newComment, at: 0)
            post.commentsCount += 1
            commentText = ""
            shouldScrollToNewComment = true // ADD THIS LINE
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
    
    @MainActor
    func updateComment(commentId: String, content: String) async {
        do {
            let updatedComment = try await FeedService.shared.updateComment(commentId: commentId, content: content)
            if let index = comments.firstIndex(where: { $0.id == commentId }) {
                comments[index] = updatedComment
            }
        } catch {
            self.error = error.localizedDescription
            print("Error updating comment: \(error)")
        }
    }
    
    // MARK: - Reply Management
    
    @MainActor
    func loadReplies(for commentId: String) async {
        isLoadingReplies[commentId] = true
        
        do {
            let response = try await FeedService.shared.getReplies(commentId: commentId, limit: 20)
            replies[commentId] = response.data
        } catch {
            self.error = error.localizedDescription
            print("Error loading replies: \(error)")
        }
        
        isLoadingReplies[commentId] = false
    }
    
    @MainActor
    func startReply(to commentId: String) {
        activeReplyCommentId = commentId
        replyText = ""
    }
    
    @MainActor
    func cancelReply() {
        activeReplyCommentId = nil
        replyText = ""
    }
    
    @MainActor
    func addReply(to commentId: String, content: String) async {
        guard !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
<<<<<<< HEAD
        isAddingReply = true
=======
        // Check content moderation
        do {
            let isSafe = try await ModerationService.shared.checkContent(content)
            if !isSafe {
                moderationError = "Your reply contains inappropriate content and cannot be posted"
                return
            }
        } catch {
            print("Moderation check failed: \(error)")
            return
        }
        
        isAddingReply = true
        moderationError = nil
>>>>>>> origin/main
        
        do {
            let newReply = try await FeedService.shared.createReply(commentId: commentId, content: content)
            
            // Add reply to the list
            if replies[commentId] == nil {
                replies[commentId] = []
            }
            replies[commentId]?.insert(newReply, at: 0)
            
            // Update comment reply count
            if let index = comments.firstIndex(where: { $0.id == commentId }) {
                comments[index].repliesCount += 1
            }
            
            // Clear reply text and active state
            replyText = ""
            activeReplyCommentId = nil
        } catch {
            self.error = error.localizedDescription
            print("Error adding reply: \(error)")
        }
        
        isAddingReply = false
    }
    
    @MainActor
    func toggleReplyLike(replyId: String, commentId: String) async {
        guard let commentReplies = replies[commentId],
              let index = commentReplies.firstIndex(where: { $0.id == replyId }) else {
            return
        }
        
        let wasLiked = replies[commentId]?[index].isLiked == true
        
        replies[commentId]?[index].isLiked = !wasLiked
        replies[commentId]?[index].likesCount += wasLiked ? -1 : 1
        
        do {
            if wasLiked {
                try await FeedService.shared.unlikeReply(replyId: replyId)
            } else {
                try await FeedService.shared.likeReply(replyId: replyId)
            }
        } catch {
            // Revert on error
            replies[commentId]?[index].isLiked = wasLiked
            replies[commentId]?[index].likesCount += wasLiked ? 1 : -1
            self.error = error.localizedDescription
            print("Error toggling reply like: \(error)")
        }
    }
    
    @MainActor
    func deleteReply(replyId: String, commentId: String) async {
        do {
            try await FeedService.shared.deleteReply(replyId: replyId)
            replies[commentId]?.removeAll { $0.id == replyId }
            
            // Update comment reply count
            if let index = comments.firstIndex(where: { $0.id == commentId }) {
                comments[index].repliesCount = max(0, comments[index].repliesCount - 1)
            }
        } catch {
            self.error = error.localizedDescription
            print("Error deleting reply: \(error)")
        }
    }
    
    @MainActor
    func updateReply(replyId: String, commentId: String, content: String) async {
        do {
            let updatedReply = try await FeedService.shared.updateReply(replyId: replyId, content: content)
            if let index = replies[commentId]?.firstIndex(where: { $0.id == replyId }) {
                replies[commentId]?[index] = updatedReply
            }
        } catch {
            self.error = error.localizedDescription
            print("Error updating reply: \(error)")
        }
    }
}
