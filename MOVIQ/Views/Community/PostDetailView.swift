import SwiftUI

struct PostDetailView: View {
    @StateObject private var viewModel: PostDetailViewModel
    @Environment(\.presentationMode) var presentationMode
    @State private var showModerationAlert = false
    
    init(post: Post) {
        _viewModel = StateObject(wrappedValue: PostDetailViewModel(post: post))
    }
    
    var body: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            VStack(spacing: 0) {
                PostDetailHeader(dismissAction: { presentationMode.wrappedValue.dismiss() })
                
                // Add ScrollViewReader to enable programmatic scrolling
                ScrollViewReader { scrollProxy in
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 16) {
                            VStack(alignment: .leading, spacing: 20) {
                                PostDetailAuthorInfo(
                                    post: viewModel.post,
                                    onDelete: {
                                        Task {
                                            do {
                                                try await viewModel.deletePost()
                                                presentationMode.wrappedValue.dismiss()
                                            } catch {
                                                print("Error deleting post: \(error)")
                                            }
                                        }
                                    },
                                    onEdit: { newContent in
                                        Task {
                                            await viewModel.updatePost(content: newContent)
                                        }
                                    }
                                )
                                
                                PostDetailContent(post: viewModel.post)
                                
                                PostDetailReactions(
                                    isLiked: $viewModel.isLiked,
                                    likeCount: $viewModel.likeCount,
                                    commentCount: viewModel.comments.count,
                                    onLikeToggle: {
                                        Task {
                                            await viewModel.toggleLike()
                                        }
                                    },
                                    onShareToggle: {
                                        // TODO: Implement share functionality
                                        print("Share post: \(viewModel.post.id)")
                                    }
                                )
                                
                                if !viewModel.comments.isEmpty {
                                    Rectangle()
                                        .fill(Color.white.opacity(0.1))
                                        .frame(height: 1)
                                        .padding(.vertical, 4)
                                    
                                    VStack(alignment: .leading, spacing: 20) {
                                        HStack {
                                            Text("Comments(\(viewModel.comments.count))")
                                                .font(.system(size: 18, weight: .bold))
                                                .foregroundColor(.white)
                                                .id("commentsHeader") // Add ID for scrolling
                                            
                                            Spacer()
                                        }
                                        .padding(.horizontal, 20)
                                        
                                        ForEach(viewModel.comments) { comment in
                                            VStack(alignment: .leading, spacing: 12) {
                                                CommentRow(
                                                    comment: comment,
                                                    onLikeToggle: {
                                                        Task {
                                                            await viewModel.toggleCommentLike(commentId: comment.id)
                                                        }
                                                    },
                                                    onReplyTap: {
                                                        viewModel.startReply(to: comment.id)
                                                    },
                                                    onShowReplies: {
                                                        Task {
                                                            await viewModel.loadReplies(for: comment.id)
                                                        }
                                                    },
                                                    onDelete: {
                                                        Task {
                                                            await viewModel.deleteComment(commentId: comment.id)
                                                        }
                                                    },
                                                    onEdit: { newContent in
                                                        Task {
                                                            await viewModel.updateComment(commentId: comment.id, content: newContent)
                                                        }
                                                    }
                                                )
                                                .id(comment.id) // Add ID to each comment for scrolling
                                                
                                                // Show replies if loaded
                                                if let replies = viewModel.replies[comment.id], !replies.isEmpty {
                                                    VStack(alignment: .leading, spacing: 10) {
                                                        ForEach(replies) { reply in
                                                            ReplyRow(
                                                                reply: reply,
                                                                onLikeToggle: {
                                                                    Task {
                                                                        await viewModel.toggleReplyLike(replyId: reply.id, commentId: comment.id)
                                                                    }
                                                                },
                                                                onDelete: {
                                                                    Task {
                                                                        await viewModel.deleteReply(replyId: reply.id, commentId: comment.id)
                                                                    }
                                                                },
                                                                onEdit: { newContent in
                                                                    Task {
                                                                        await viewModel.updateReply(replyId: reply.id, commentId: comment.id, content: newContent)
                                                                    }
                                                                }
                                                            )
                                                        }
                                                    }
                                                    .transition(.opacity)
                                                }
                                                
                                                // Loading indicator for replies
                                                if viewModel.isLoadingReplies[comment.id] == true {
                                                    HStack {
                                                        Spacer()
                                                        ProgressView()
                                                            .tint(.white.opacity(0.5))
                                                        Spacer()
                                                    }
                                                    .padding(.leading, 52)
                                                }
                                                
                                                // Reply input box (if this comment is active for reply)
                                                if viewModel.activeReplyCommentId == comment.id {
                                                    HStack(spacing: 8) {
                                                        TextField("", text: $viewModel.replyText)
                                                            .placeholder(when: viewModel.replyText.isEmpty) {
                                                                Text("Write a reply...")
                                                                    .foregroundColor(.white.opacity(0.4))
                                                                    .font(.system(size: 14))
                                                            }
                                                            .foregroundColor(.white)
                                                            .font(.system(size: 14))
                                                            .padding(.horizontal, 12)
                                                            .padding(.vertical, 8)
                                                            .background(
                                                                RoundedRectangle(cornerRadius: 20)
                                                                    .fill(Color(hex: "#2D0F56").opacity(0.3))
                                                                    .overlay(
                                                                        RoundedRectangle(cornerRadius: 20)
                                                                            .stroke(Color.white.opacity(0.06), lineWidth: 1)
                                                                    )
                                                            )
                                                            .disabled(viewModel.isAddingReply)
                                                        
                                                        Button(action: {
                                                            viewModel.cancelReply()
                                                        }) {
                                                            Image(systemName: "xmark.circle.fill")
                                                                .font(.system(size: 20))
                                                                .foregroundColor(.white.opacity(0.5))
                                                        }
                                                        
                                                        Button(action: {
                                                            Task {
                                                                await viewModel.addReply(to: comment.id, content: viewModel.replyText)
                                                            }
                                                        }) {
                                                            if viewModel.isAddingReply {
                                                                ProgressView()
                                                                    .frame(width: 32, height: 32)
                                                            } else {
                                                                Image(systemName: "paperplane.fill")
                                                                    .font(.system(size: 16))
                                                                    .foregroundColor(.white)
                                                                    .frame(width: 32, height: 32)
                                                                    .background(
                                                                        LinearGradient(
                                                                            colors: [Color(hex: "#A259FF"), Color(hex: "#7B2CBF")],
                                                                            startPoint: .topLeading,
                                                                            endPoint: .bottomTrailing
                                                                        )
                                                                    )
                                                                    .clipShape(Circle())
                                                            }
                                                        }
                                                        .disabled(viewModel.replyText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || viewModel.isAddingReply)
                                                    }
                                                    .padding(.leading, 52)
                                                    .transition(.move(edge: .top).combined(with: .opacity))
                                                }
                                            }
                                            .padding(.horizontal, 20)
                                        }
                                    }
                                }
                                
                                if viewModel.isLoadingComments {
                                    HStack {
                                        Spacer()
                                        ProgressView()
                                        Spacer()
                                    }
                                    .padding()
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
                    .onChange(of: viewModel.shouldScrollToNewComment) { oldValue, newValue in
                        // Only scroll when explicitly triggered by adding a comment
                        if newValue, let firstComment = viewModel.comments.first {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    scrollProxy.scrollTo(firstComment.id, anchor: .top)
                                }
                                // Reset the flag
                                viewModel.shouldScrollToNewComment = false
                            }
                        }
                    }
                }
                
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
                            .disabled(viewModel.isLoading)
                        
                        Button(action: {}) {
                            Image(systemName: "face.smiling")
                                .font(.system(size: 22))
                                .foregroundColor(.white.opacity(0.7))
                        }
                        
                        Button(action: {
                            Task {
                                await viewModel.addComment(viewModel.commentText)
                            }
                        }) {
                            if viewModel.isLoading {
                                ProgressView()
                                    .frame(width: 44, height: 44)
                            } else {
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
                        .disabled(viewModel.commentText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || viewModel.isLoading)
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
        .alert("Inappropriate Content", isPresented: $showModerationAlert) {
            Button("OK", role: .cancel) {
                viewModel.moderationError = nil
            }
        } message: {
            Text(viewModel.moderationError ?? "Your content contains inappropriate language and cannot be posted")
        }
        .onChange(of: viewModel.moderationError) { oldValue, newValue in
            if newValue != nil {
                showModerationAlert = true
            }
        }
    }
}

struct PostDetailView_Previews: PreviewProvider {
    static var previews: some View {
        PostDetailView(post: Post.mock)
            .background(Color.black)
    }
}
