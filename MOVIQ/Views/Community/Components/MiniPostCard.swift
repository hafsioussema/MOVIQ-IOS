import SwiftUI

struct MiniPostCard: View {
    let post: PostModel
    @State private var isLiked = false
    
    var sentimentColor: Color {
        guard let emotion = post.emotion else { return Color.gray }
        switch emotion {
        case .happy, .excited:
            return Color.green
        case .sad, .angry:
            return Color.red
        default:
            return Color.gray
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Movie thumbnail or gradient
            if let movie = post.movieLink {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.clear)
                    .frame(width: 160, height: 200)
                    .overlay(
                        VStack {
                            Spacer()
                            Text(movie.title)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                                .lineLimit(2)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 8)
                                .padding(.bottom, 12)
                        }
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(sentimentColor.opacity(0.6), lineWidth: 2)
                    )
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.clear)
                    .frame(width: 160, height: 200)
            }
            
            // Author info
            HStack(spacing: 8) {
                Circle()
                    .fill(Color.clear)
                    .frame(width: 24, height: 24)
                    .overlay(
                        Text(post.author.username.prefix(1))
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.white)
                    )
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("@\(post.author.username)")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                    
                    if let emotion = post.emotion {
                        HStack(spacing: 3) {
                            Text(emotion.emoji)
                                .font(.system(size: 9))
                            Text(emotion.rawValue)
                                .font(.system(size: 9, weight: .medium))
                                .foregroundColor(emotion.color)
                        }
                    }
                }
                
                Spacer()
                
                // Quick like
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        isLiked.toggle()
                    }
                }) {
                    Image(systemName: isLiked ? "heart.fill" : "heart")
                        .font(.system(size: 16))
                        .foregroundColor(isLiked ? Color(hex: "#A259FF") : .white.opacity(0.6))
                        .scaleEffect(isLiked ? 1.2 : 1.0)
                }
            }
        }
        .frame(width: 160)
        .padding(10)
    }
}

struct MiniPostCard_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            HStack {
                MiniPostCard(post: PostModel.mockPosts()[0])
                MiniPostCard(post: PostModel.mockPosts()[1])
                Spacer()
            }
            .padding()
        }
        .previewDevice("iPhone 14")
    }
}
