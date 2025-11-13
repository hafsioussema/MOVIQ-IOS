import SwiftUI

struct PostCardView: View {
    let post: PostModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Author Row - Avatar and username
            HStack(alignment: .center, spacing: 12) {
                // Avatar with purple gradient border
                ZStack {
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [Color(hex: "#A259FF"), Color.purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 3
                        )
                        .frame(width: 56, height: 56)
                    
                    Circle()
                        .fill(Color(hex: "#2D0F56"))
                        .frame(width: 50, height: 50)

                    Text(post.author.username.prefix(1))
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(post.author.username)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("\(post.timestamp, formatter: DateFormatter.feedDateFormatter)")
                        .font(.system(size: 13))
                        .foregroundColor(Color.white.opacity(0.5))
                }
                
                Spacer()
            }

            // Text content
            if !post.text.isEmpty {
                Text(post.text)
                    .foregroundColor(.white)
                    .font(.system(size: 15))
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            // Emotion tags (like "Joy", "Thrill")
            if let emotion = post.emotion {
                HStack(spacing: 8) {
                    Text(emotion.rawValue.capitalized)
                        .font(.system(size: 13, weight: .semibold))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color(hex: "#C8A05C").opacity(0.3))
                        .foregroundColor(Color(hex: "#C8A05C"))
                        .cornerRadius(20)
                    
                    // Add more emotion tags if needed
                    if post.isTrending {
                        Text("Trending")
                            .font(.system(size: 13, weight: .semibold))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color(hex: "#8B5A3C").opacity(0.3))
                            .foregroundColor(Color(hex: "#8B5A3C"))
                            .cornerRadius(20)
                    }
                }
            }

            // Movie Link Card
            if let movie = post.movieLink {
                HStack(spacing: 16) {
                    // Movie poster
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(hex: "#2A2A2A"))
                        .frame(width: 60, height: 85)
                        .overlay(
                            Text("🎬")
                                .font(.system(size: 28))
                        )

                    VStack(alignment: .leading, spacing: 6) {
                        Text(movie.title)
                            .foregroundColor(.white)
                            .font(.system(size: 16, weight: .bold))
                        
                        Text(movie.genre)
                            .font(.system(size: 13))
                            .foregroundColor(Color.white.opacity(0.6))
                    }

                    Spacer()
                }
                .padding(14)
                .background(Color(hex: "#2A2A2A").opacity(0.5))
                .cornerRadius(12)
            }
            
            // Media/Images - Below movie tag
            if !post.media.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(0..<post.media.count, id: \.self) { idx in
                            RoundedRectangle(cornerRadius: 16)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(hex: "#4A90E2").opacity(0.6),
                                            Color(hex: "#9B59B6").opacity(0.6),
                                            Color(hex: "#E91E63").opacity(0.4)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: post.media.count == 1 ? UIScreen.main.bounds.width - 64 : 280, height: 200)
                                .overlay(
                                    Text("Image \(idx + 1)")
                                        .foregroundColor(.white.opacity(0.4))
                                        .font(.system(size: 14))
                                )
                        }
                    }
                }
            }

            // Divider
            Rectangle()
                .fill(Color.white.opacity(0.1))
                .frame(height: 1)
            
            // Interactions - Icon + Count layout
            HStack(spacing: 30) {
                // Like
                ReactionButton(
                    systemName: "heart",
                    count: post.likes,
                    tint: Color.white.opacity(0.8)
                )
                
                // Comment
                ReactionButton(
                    systemName: "message",
                    count: post.comments.count,
                    tint: Color.white.opacity(0.8)
                )
                
                // Share
                ReactionButton(
                    systemName: "paperplane",
                    count: 189,
                    tint: Color.white.opacity(0.8)
                )

                Spacer()

                // Bookmark
                Button(action: {}) {
                    Image(systemName: "bookmark")
                        .font(.system(size: 22))
                        .foregroundColor(.white.opacity(0.8))
                }
            }

        }
        .padding(20)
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
                    post.isTrending ? 
                        LinearGradient(colors: [Color.yellow.opacity(0.4), Color.orange.opacity(0.3)], startPoint: .topLeading, endPoint: .bottomTrailing) :
                        LinearGradient(colors: [Color.white.opacity(0.08), Color.white.opacity(0.04)], startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 1
                )
        )
        .shadow(color: Color.black.opacity(0.4), radius: 10, x: 0, y: 4)
    }
}

struct PostCardView_Previews: PreviewProvider {
    static var previews: some View {
        VStack { PostCardView(post: PostModel.mockPosts()[0]) }
            .padding()
            .background(Color.black.edgesIgnoringSafeArea(.all))
    }
}
