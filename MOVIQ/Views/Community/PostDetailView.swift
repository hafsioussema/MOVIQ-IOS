import SwiftUI

struct PostDetailView: View {
    @StateObject private var viewModel: PostDetailViewModel
    @Environment(\.presentationMode) var presentationMode
    
    init(post: PostModel) {
        _viewModel = StateObject(wrappedValue: PostDetailViewModel(post: post))
    }
    
    var body: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            VStack(spacing: 0) {
                PostDetailHeader(dismissAction: { presentationMode.wrappedValue.dismiss() })
                
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        PostDetailAuthorInfo(post: viewModel.post)
                        
                        PostDetailContent(post: viewModel.post)
                        
                        PostDetailReactions(
                            isLiked: $viewModel.isLiked,
                            likeCount: $viewModel.likeCount,
                            commentCount: viewModel.post.comments.count,
                            onLikeToggle: viewModel.toggleLike
                        )
                        
                        PostDetailCommentsSection(comments: viewModel.post.comments)
                    }
                    .padding(.top, 8)
                }
                
                CommentInputBar(
                    commentText: $viewModel.commentText,
                    onSend: {
                        viewModel.addComment(viewModel.commentText)
                    }
                )
            }
        }
        .navigationBarHidden(true)
    }
}

struct PostDetailView_Previews: PreviewProvider {
    static var previews: some View {
        PostDetailView(post: PostModel.mockPosts()[0])
            .background(Color.black)
    }
}
 
