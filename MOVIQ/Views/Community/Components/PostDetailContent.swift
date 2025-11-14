import SwiftUI
import AVKit

struct PostDetailContent: View {
    let post: Post
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Post text
            Text(post.content)
                .font(.system(size: 16))
                .foregroundColor(.white)
                .lineSpacing(6)
                .padding(.horizontal, 20)
            
            // Emoji reaction
            if post.mood != nil {
                HStack {
                    Text(post.mood?.emoji ?? "")
                        .font(.system(size: 24))
                }
                .padding(.horizontal, 20)
            }
            
            // Movie card
            if let tmdb = post.tmdbMovieId {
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
                        Text("TMDB #\(tmdb)")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("Tagged movie")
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
            
            // Image/Video/GIF
            if let mediaURL = post.mediaURL {
                switch post.mediaType {
                case .image:
                    AsyncImage(url: mediaURL) { phase in
                        if let image = phase.image {
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(maxWidth: .infinity)
                                .frame(height: 250)
                                .clipShape(RoundedRectangle(cornerRadius: 20))
                                .clipped()
                                .padding(.horizontal, 20)
                        } else if phase.error != nil {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color(hex: "#2D0F56").opacity(0.5))
                                .frame(height: 250)
                                .overlay(
                                    VStack(spacing: 8) {
                                        Image(systemName: "photo.fill")
                                            .font(.system(size: 50))
                                            .foregroundColor(.white.opacity(0.3))
                                        Text("Image unavailable")
                                            .font(.system(size: 14))
                                            .foregroundColor(.white.opacity(0.4))
                                    }
                                )
                                .padding(.horizontal, 20)
                        } else {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color(hex: "#2D0F56").opacity(0.5))
                                .frame(height: 250)
                                .overlay(
                                    ProgressView()
                                        .tint(.white)
                                )
                                .padding(.horizontal, 20)
                        }
                    }
                    
                case .video:
                    PostVideoPlayer(
                        url: mediaURL,
                        height: 250,
                        cornerRadius: 20,
                        showControls: true
                    )
                    .padding(.horizontal, 20)
                    
                case .gif:
                    AsyncImage(url: mediaURL) { phase in
                        if let image = phase.image {
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(maxWidth: .infinity)
                                .frame(height: 250)
                                .clipShape(RoundedRectangle(cornerRadius: 20))
                                .clipped()
                                .overlay(
                                    VStack {
                                        HStack {
                                            Spacer()
                                            Text("GIF")
                                                .font(.system(size: 12, weight: .bold))
                                                .foregroundColor(.white)
                                                .padding(.horizontal, 10)
                                                .padding(.vertical, 5)
                                                .background(Color.black.opacity(0.6))
                                                .cornerRadius(6)
                                                .padding(12)
                                        }
                                        Spacer()
                                    }
                                )
                                .padding(.horizontal, 20)
                        } else if phase.error != nil {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color(hex: "#2D0F56").opacity(0.5))
                                .frame(height: 250)
                                .overlay(
                                    VStack(spacing: 8) {
                                        Image(systemName: "gifbackward")
                                            .font(.system(size: 50))
                                            .foregroundColor(.white.opacity(0.3))
                                        Text("GIF unavailable")
                                            .font(.system(size: 14))
                                            .foregroundColor(.white.opacity(0.4))
                                    }
                                )
                                .padding(.horizontal, 20)
                        } else {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color(hex: "#2D0F56").opacity(0.5))
                                .frame(height: 250)
                                .overlay(
                                    ProgressView()
                                        .tint(.white)
                                )
                                .padding(.horizontal, 20)
                        }
                    }
                    
                case .none:
                    // Fallback if mediaType is nil but mediaURL exists
                    AsyncImage(url: mediaURL) { phase in
                        if let image = phase.image {
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(maxWidth: .infinity)
                                .frame(height: 250)
                                .clipShape(RoundedRectangle(cornerRadius: 20))
                                .clipped()
                                .padding(.horizontal, 20)
                        } else if phase.error != nil {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color(hex: "#2D0F56").opacity(0.5))
                                .frame(height: 250)
                                .overlay(
                                    VStack(spacing: 8) {
                                        Image(systemName: "photo.fill")
                                            .font(.system(size: 50))
                                            .foregroundColor(.white.opacity(0.3))
                                        Text("Media unavailable")
                                            .font(.system(size: 14))
                                            .foregroundColor(.white.opacity(0.4))
                                    }
                                )
                                .padding(.horizontal, 20)
                        } else {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color(hex: "#2D0F56").opacity(0.5))
                                .frame(height: 250)
                                .overlay(
                                    ProgressView()
                                        .tint(.white)
                                )
                                .padding(.horizontal, 20)
                        }
                    }
                }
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
                PostDetailContent(post: Post.mock)
            }
        }
        .previewDevice("iPhone 14")
    }
}
