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
            
            // Hashtags below content
            if !post.parsedTags.isEmpty {
                HashtagsView(tags: post.parsedTags)
                    .padding(.horizontal, 20)
            }
            
            // Movie card with actual data
            if let movieData = post.movieData {
                HStack(spacing: 12) {
                    // Movie Poster
                    if let posterURLString = movieData.poster, let posterURL = URL(string: posterURLString) {
                        AsyncImage(url: posterURL) { phase in
                            if let image = phase.image {
                                image
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 60, height: 85)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            } else if phase.error != nil {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color(hex: "#3D2D42"))
                                    .frame(width: 60, height: 85)
                                    .overlay(
                                        Image(systemName: "film")
                                            .font(.system(size: 24))
                                            .foregroundColor(.white.opacity(0.4))
                                    )
                            } else {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color(hex: "#3D2D42"))
                                    .frame(width: 60, height: 85)
                                    .overlay(ProgressView().tint(.white))
                            }
                        }
                    } else {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color(hex: "#3D2D42"))
                            .frame(width: 60, height: 85)
                            .overlay(
                                Image(systemName: "film")
                                    .font(.system(size: 24))
                                    .foregroundColor(.white.opacity(0.4))
                            )
                    }
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text(movieData.title)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .lineLimit(2)
                        
                        if !movieData.genres.isEmpty {
                            Text(movieData.genres.prefix(2).joined(separator: " • "))
                                .font(.system(size: 14))
                                .foregroundColor(.white.opacity(0.7))
                                .lineLimit(1)
                        }
                        
                        if let rating = movieData.rating {
                            HStack(spacing: 4) {
                                Text("⭐")
                                    .font(.system(size: 12))
                                Text(String(format: "%.1f", rating))
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(.white.opacity(0.8))
                            }
                        }
                    }
                    
                    Spacer()
                }
                .padding(14)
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
                    AnimatedGIFFromURL(url: mediaURL)
                        .frame(maxWidth: .infinity)
                        .frame(height: 250)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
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
