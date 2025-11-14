import SwiftUI

struct ReplyRow: View {
    let reply: CommentReply
    let onLikeToggle: () -> Void
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Avatar (smaller for replies)
            Circle()
                .fill(Color(hex: "#8B7355").opacity(0.5))
                .frame(width: 32, height: 32)
                .overlay(
                    Text((reply.user.username ?? "U").prefix(1))
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                )
            
            VStack(alignment: .leading, spacing: 6) {
                Text(reply.user.username ?? "Unknown")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white.opacity(0.95))
                
                Text(reply.content)
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.85))
                    .lineSpacing(3)
                
                // Actions: Like, Timestamp
                HStack(spacing: 12) {
                    // Like button
                    Button(action: onLikeToggle) {
                        HStack(spacing: 4) {
                            Image(systemName: reply.isLiked == true ? "heart.fill" : "heart")
                                .font(.system(size: 13))
                                .foregroundColor(reply.isLiked == true ? Color(hex: "#A259FF") : .white.opacity(0.5))
                            
                            if reply.likesCount > 0 {
                                Text("\(reply.likesCount)")
                                    .font(.system(size: 12))
                                    .foregroundColor(.white.opacity(0.5))
                            }
                        }
                    }
                    
                    Spacer()
                    
                    // Timestamp
                    Text(reply.createdAt, formatter: DateFormatter.feedDateFormatter)
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.4))
                }
                .padding(.top, 2)
            }
            
            Spacer()
        }
        .padding(.leading, 20) // Indent replies
    }
}

struct ReplyRow_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            VStack {
                ReplyRow(
                    reply: CommentReply.mock,
                    onLikeToggle: {}
                )
                Spacer()
            }
            .padding()
        }
        .previewDevice("iPhone 14")
    }
}
