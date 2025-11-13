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
                    VStack(alignment: .leading, spacing: 16) {
                        // Post card with same style as feed - including comments
                        VStack(alignment: .leading, spacing: 20) {
                            PostDetailAuthorInfo(post: viewModel.post)
                            
                            PostDetailContent(post: viewModel.post)
                            
                            PostDetailReactions(
                                isLiked: $viewModel.isLiked,
                                likeCount: $viewModel.likeCount,
                                commentCount: viewModel.post.comments.count,
                                onLikeToggle: viewModel.toggleLike
                            )
                            
                            // Divider before comments
                            if !viewModel.post.comments.isEmpty {
                                Rectangle()
                                    .fill(Color.white.opacity(0.1))
                                    .frame(height: 1)
                                    .padding(.vertical, 4)
                                
                                PostDetailCommentsSection(comments: viewModel.post.comments)
                            }
                        }
                        .padding(.top, 20)
                        .padding(.vertical,10)
                        .background(
                            RoundedRectangle(cornerRadius: 24)
                                .fill(
                                    LinearGradient(
                                        colors: [Color(hex: "#1E0A3A"), Color(hex: "#2D0F56")],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .opacity(0.6)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .stroke(
                                    viewModel.post.isTrending ?
                                        LinearGradient(colors: [Color.yellow.opacity(0.4), Color.orange.opacity(0.3)], startPoint: .topLeading, endPoint: .bottomTrailing) :
                                        LinearGradient(colors: [Color.white.opacity(0.08), Color.white.opacity(0.04)], startPoint: .topLeading, endPoint: .bottomTrailing),
                                    lineWidth: 1
                                )
                        )
                        .shadow(color: Color.black.opacity(0.4), radius: 10, x: 0, y: 4)
                        .padding(.horizontal, 10)
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 10)
                }
                
                // Comment input box with matching style
                VStack(spacing: 0) {
                    HStack(spacing: 12) {
                        TextField("", text: $viewModel.commentText)
                            .placeholder(when: viewModel.commentText.isEmpty) {
                                Text("Add a comment...")
                                    .foregroundColor(.white.opacity(0.4))
                                    .font(.system(size: 15))
                            }
                            .foregroundColor(.white)
                            .font(.system(size: 15))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 25)
                                    .fill(Color(hex: "#2D0F56").opacity(0.5))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 25)
                                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                                    )
                            )
                        
                        Button(action: {}) {
                            Image(systemName: "face.smiling")
                                .font(.system(size: 22))
                                .foregroundColor(.white.opacity(0.7))
                        }
                        
                        Button(action: {
                            viewModel.addComment(viewModel.commentText)
                        }) {
                            Image(systemName: "paperplane.fill")
                                .font(.system(size: 18))
                                .foregroundColor(.white)
                                .frame(width: 44, height: 44)
                                .background(
                                    LinearGradient(
                                        colors: [Color(hex: "#A259FF"), Color(hex: "#7B2CBF")],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .clipShape(Circle())
                                .shadow(color: Color(hex: "#A259FF").opacity(0.3), radius: 8, x: 0, y: 4)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 0)
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: "#1E0A3A"), Color(hex: "#2D0F56")],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .opacity(0.95)
                            .overlay(
                                Rectangle()
                                    .fill(Color.white.opacity(0.05))
                                    .frame(height: 1),
                                alignment: .top
                            )
                    )
                }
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
 
