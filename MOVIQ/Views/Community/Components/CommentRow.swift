import SwiftUI

struct CommentRow: View {
    let comment: Comment
    let onLikeToggle: () -> Void
    let onReplyTap: () -> Void
    let onShowReplies: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                // Avatar
                Circle()
                    .fill(Color(hex: "#D4A574").opacity(0.6))
                    .frame(width: 40, height: 40)
                    .overlay(
                        Text((comment.user.username ?? "U").prefix(1))
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                    )
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(comment.user.username ?? "Unknown")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(comment.content)
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.9))
                        .lineSpacing(4)
                    
                    // Actions: Like, Reply, View Replies
                    HStack(spacing: 16) {
                        // Like button
                        Button(action: onLikeToggle) {
                            HStack(spacing: 4) {
                                Image(systemName: comment.isLiked == true ? "heart.fill" : "heart")
                                    .font(.system(size: 14))
                                    .foregroundColor(comment.isLiked == true ? Color(hex: "#A259FF") : .white.opacity(0.6))
                                
                                if comment.likesCount > 0 {
                                    Text("\(comment.likesCount)")
                                        .font(.system(size: 13))
                                        .foregroundColor(.white.opacity(0.6))
                                }
                            }
                        }
                        
                        // Reply button
                        Button(action: onReplyTap) {
                            Text("Reply")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.white.opacity(0.6))
                        }
                        
                        // View replies button (if replies exist)
                        if comment.repliesCount > 0 {
                            Button(action: onShowReplies) {
                                HStack(spacing: 4) {
                                    Image(systemName: "bubble.left")
                                        .font(.system(size: 12))
                                    Text("\(comment.repliesCount) \(comment.repliesCount == 1 ? "reply" : "replies")")
                                        .font(.system(size: 13, weight: .medium))
                                }
                                .foregroundColor(Color(hex: "#A259FF"))
                            }
                        }
                        
                        Spacer()
                        
                        // Timestamp
                        Text(comment.createdAt, formatter: DateFormatter.feedDateFormatter)
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    .padding(.top, 4)
                }
                
                Spacer()
            }
        }
    }
}

struct CommentRow_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            VStack {
                CommentRow(
                    comment: Comment.mock,
                    onLikeToggle: {},
                    onReplyTap: {},
                    onShowReplies: {}
                )
                Spacer()
            }
            .padding()
        }
        .previewDevice("iPhone 14")
    }
}
