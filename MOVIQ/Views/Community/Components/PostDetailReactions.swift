import SwiftUI

struct PostDetailReactions: View {
    @Binding var isLiked: Bool
    @Binding var likeCount: Int
    let commentCount: Int
    let onLikeToggle: () -> Void
    let onShareToggle: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            // Reactions
            HStack(spacing: 30) {
                // Like - Functional
                Button(action: onLikeToggle) {
                    HStack(spacing: 8) {
                        Image(systemName: isLiked ? "heart.fill" : "heart")
                            .font(.system(size: 22))
                            .foregroundColor(isLiked ? Color(hex: "#A259FF") : .white)
                        
                        Text("\(likeCount >= 1000 ? String(format: "%.1fk", Double(likeCount) / 1000.0) : "\(likeCount)")")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                    }
                }
                
                // Comment - Display only (non-functional)
                HStack(spacing: 8) {
                    Image(systemName: "message")
                        .font(.system(size: 22))
                        .foregroundColor(.white)
                    
                    Text("\(commentCount)")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                }
                
                // Share - Empty action for future implementation
                Button(action: onShareToggle) {
                    Image(systemName: "paperplane")
                        .font(.system(size: 22))
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            
            // Divider
            Rectangle()
                .fill(Color.white.opacity(0.1))
                .frame(height: 1)
                .padding(.horizontal, 20)
        }
    }
}

struct PostDetailReactions_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            VStack {
                PostDetailReactions(
                    isLiked: .constant(false),
                    likeCount: .constant(234),
                    commentCount: 12,
                    onLikeToggle: {},
                    onShareToggle: {}
                )
                Spacer()
            }
        }
        .previewDevice("iPhone 14")
    }
}
