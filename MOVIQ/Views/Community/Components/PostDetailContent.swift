import SwiftUI

struct PostDetailContent: View {
    let post: PostModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Post text
            Text(post.text)
                .font(.system(size: 16))
                .foregroundColor(.white)
                .lineSpacing(6)
                .padding(.horizontal, 20)
            
            // Emoji reaction
            if post.emotion != nil {
                HStack {
                    Text("🤯")
                        .font(.system(size: 24))
                }
                .padding(.horizontal, 20)
            }
            
            // Movie card
            if let movie = post.movieLink {
                HStack(spacing: 16) {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(hex: "#3D2D42"))
                        .frame(width: 70, height: 100)
                        .overlay(
                            Image(systemName: "film")
                                .font(.system(size: 30))
                                .foregroundColor(.white.opacity(0.4))
                        )
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text(movie.title)
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text(movie.genre)
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    
                    Spacer()
                }
                .padding(16)
                .background(Color(hex: "#2A2232").opacity(0.6))
                .cornerRadius(16)
                .padding(.horizontal, 20)
            }
            
            // Image
            if !post.media.isEmpty {
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: "#4A6B5E"),
                                Color(hex: "#8B7355")
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(height: 250)
                    .overlay(
                        Image(systemName: "photo")
                            .font(.system(size: 50))
                            .foregroundColor(.white.opacity(0.3))
                    )
                    .padding(.horizontal, 20)
            }
        }
    }
}

struct PostDetailContent_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            ScrollView {
                PostDetailContent(post: PostModel.mockPosts()[0])
            }
        }
        .previewDevice("iPhone 14")
    }
}
