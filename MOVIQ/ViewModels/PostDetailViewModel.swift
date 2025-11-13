import SwiftUI

class PostDetailViewModel: ObservableObject {
    @Published var post: PostModel
    @Published var commentText: String = ""
    @Published var isLiked: Bool = false
    @Published var likeCount: Int
    
    init(post: PostModel) {
        self.post = post
        self.likeCount = post.likes
    }
    
    func toggleLike() {
        isLiked.toggle()
        likeCount += isLiked ? 1 : -1
    }
    
    func addComment(_ text: String) {
        // Add comment logic here
        commentText = ""
    }
}
