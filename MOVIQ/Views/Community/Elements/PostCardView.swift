import SwiftUI
import AVKit

struct PostCardView: View {
    let post: Post
    let onLikeToggle: () -> Void
    let onShareToggle: () -> Void

    private var isTrending: Bool {
        (post.likesCount + post.commentsCount) > 100
    }
    
    private var avatarURL: URL? {
        if let avatar = post.user.avatar {
            return URL(string: APIService.shared.baseURL + "/uploads/" + avatar)
        } else {
            let gender = post.user.gender ?? "boy"
            let username = post.user.username ?? "user"
            let base = gender == "girl" ? "https://avatar.iran.liara.run/public/girl" : "https://avatar.iran.liara.run/public/boy"
            return URL(string: "\(base)?username=\(username)")
        }
    }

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
                    
                    AsyncImage(url: avatarURL) { phase in
                        if let image = phase.image {
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(width: 50, height: 50)
                                .clipShape(Circle())
                        } else if phase.error != nil {
                            Circle()
                                .fill(Color(hex: "#2D0F56"))
                                .frame(width: 50, height: 50)
                                .overlay(
                                    Image(systemName: "person.fill")
                                        .font(.system(size: 20))
                                        .foregroundColor(.white.opacity(0.6))
                                )
                        } else {
                            Circle()
                                .fill(Color(hex: "#2D0F56"))
                                .frame(width: 50, height: 50)
                                .overlay(
                                    ProgressView()
                                        .tint(.white)
                                )
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(post.user.username ?? "Unknown")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("\(post.createdAt, formatter: DateFormatter.feedDateFormatter)")
                        .font(.system(size: 13))
                        .foregroundColor(Color.white.opacity(0.5))
                }
                
                Spacer()
            }

            // Text content
            if !post.content.isEmpty {
                Text(post.content)
                    .foregroundColor(.white)
                    .font(.system(size: 15))
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            // Emotion tags (like "Joy", "Thrill")
            if let mood = post.mood {
                HStack(spacing: 8) {
                    Text(mood.rawValue.capitalized)
                        .font(.system(size: 13, weight: .semibold))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color(hex: "#C8A05C").opacity(0.3))
                        .foregroundColor(Color(hex: "#C8A05C"))
                        .cornerRadius(20)
                    
                    // Add more emotion tags if needed
                    if isTrending {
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
            if let tmdb = post.tmdbMovieId {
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
                        Text("TMDB #\(tmdb)")
                            .foregroundColor(.white)
                            .font(.system(size: 16, weight: .bold))
                        
                        Text("Tagged movie")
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
            if let mediaURL = post.mediaURL {
                switch post.mediaType {
                case .image:
                    AsyncImage(url: mediaURL) { phase in
                        if let image = phase.image {
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(width: UIScreen.main.bounds.width - 64, height: 200)
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                                .clipped()
                        } else if phase.error != nil {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(hex: "#2D0F56").opacity(0.5))
                                .frame(width: UIScreen.main.bounds.width - 64, height: 200)
                                .overlay(
                                    VStack(spacing: 8) {
                                        Image(systemName: "photo.fill")
                                            .font(.system(size: 32))
                                            .foregroundColor(.white.opacity(0.4))
                                        Text("Image unavailable")
                                            .font(.system(size: 12))
                                            .foregroundColor(.white.opacity(0.4))
                                    }
                                )
                        } else {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(hex: "#2D0F56").opacity(0.5))
                                .frame(width: UIScreen.main.bounds.width - 64, height: 200)
                                .overlay(
                                    ProgressView()
                                        .tint(.white)
                                )
                        }
                    }
                    
                case .video:
                    PostVideoPlayer(
                        url: mediaURL,
                        height: 200,
                        cornerRadius: 16,
                        showControls: false
                    )
                    .frame(width: UIScreen.main.bounds.width - 64, height: 200)
                    
                case .gif:
                    AsyncImage(url: mediaURL) { phase in
                        if let image = phase.image {
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(width: UIScreen.main.bounds.width - 64, height: 200)
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                                .clipped()
                                .overlay(
                                    VStack {
                                        HStack {
                                            Spacer()
                                            Text("GIF")
                                                .font(.system(size: 10, weight: .bold))
                                                .foregroundColor(.white)
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 4)
                                                .background(Color.black.opacity(0.6))
                                                .cornerRadius(4)
                                                .padding(8)
                                        }
                                        Spacer()
                                    }
                                )
                        } else if phase.error != nil {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(hex: "#2D0F56").opacity(0.5))
                                .frame(width: UIScreen.main.bounds.width - 64, height: 200)
                                .overlay(
                                    VStack(spacing: 8) {
                                        Image(systemName: "gifbackward")
                                            .font(.system(size: 32))
                                            .foregroundColor(.white.opacity(0.4))
                                        Text("GIF unavailable")
                                            .font(.system(size: 12))
                                            .foregroundColor(.white.opacity(0.4))
                                    }
                                )
                        } else {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(hex: "#2D0F56").opacity(0.5))
                                .frame(width: UIScreen.main.bounds.width - 64, height: 200)
                                .overlay(
                                    ProgressView()
                                        .tint(.white)
                                )
                        }
                    }
                    
                case .none:
                    // Fallback if mediaType is nil but mediaURL exists
                    AsyncImage(url: mediaURL) { phase in
                        if let image = phase.image {
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(width: UIScreen.main.bounds.width - 64, height: 200)
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                                .clipped()
                        } else if phase.error != nil {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(hex: "#2D0F56").opacity(0.5))
                                .frame(width: UIScreen.main.bounds.width - 64, height: 200)
                                .overlay(
                                    VStack(spacing: 8) {
                                        Image(systemName: "photo.fill")
                                            .font(.system(size: 32))
                                            .foregroundColor(.white.opacity(0.4))
                                        Text("Media unavailable")
                                            .font(.system(size: 12))
                                            .foregroundColor(.white.opacity(0.4))
                                    }
                                )
                        } else {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(hex: "#2D0F56").opacity(0.5))
                                .frame(width: UIScreen.main.bounds.width - 64, height: 200)
                                .overlay(
                                    ProgressView()
                                        .tint(.white)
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
                // Like - Functional with isLiked state
                Button(action: onLikeToggle) {
                    HStack(spacing: 8) {
                        Image(systemName: post.isLiked == true ? "heart.fill" : "heart")
                            .font(.system(size: 20, weight: .regular))
                            .foregroundColor(post.isLiked == true ? Color(hex: "#A259FF") : Color.white.opacity(0.7))
                        
                        if post.likesCount > 0 {
                            Text("\(post.likesCount >= 1000 ? String(format: "%.1fk", Double(post.likesCount) / 1000.0) : "\(post.likesCount)")")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(Color.white.opacity(0.9))
                        }
                    }
                }
                .buttonStyle(PlainButtonStyle())
                
                // Comment - Display only (non-functional)
                HStack(spacing: 8) {
                    Image(systemName: "message")
                        .font(.system(size: 20, weight: .regular))
                        .foregroundColor(Color.white.opacity(0.7))
                    
                    if post.commentsCount > 0 {
                        Text("\(post.commentsCount >= 1000 ? String(format: "%.1fk", Double(post.commentsCount) / 1000.0) : "\(post.commentsCount)")")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(Color.white.opacity(0.9))
                    }
                }
                
                // Share - Empty action for future implementation
                Button(action: onShareToggle) {
                    Image(systemName: "paperplane")
                        .font(.system(size: 20, weight: .regular))
                        .foregroundColor(Color.white.opacity(0.7))
                }
                .buttonStyle(PlainButtonStyle())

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
                    isTrending ? 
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
        VStack { PostCardView(post: Post.mock, onLikeToggle: {}, onShareToggle: {}) }
            .padding()
            .background(Color.black.edgesIgnoringSafeArea(.all))
    }
}
