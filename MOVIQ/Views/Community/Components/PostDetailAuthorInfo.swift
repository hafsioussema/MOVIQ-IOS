import SwiftUI

struct PostDetailAuthorInfo: View {
    let post: Post
    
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
        HStack(spacing: 12) {
            
            // Avatar circle with AsyncImage
            AsyncImage(url: avatarURL) { phase in
                if let image = phase.image {
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(width: 50, height: 50)
                        .clipShape(Circle())
                } else if phase.error != nil {
                    Circle()
                        .fill(Color(hex: "#D4A574"))
                        .frame(width: 50, height: 50)
                        .overlay(
                            Image(systemName: "person.fill")
                                .font(.system(size: 20))
                                .foregroundColor(.white.opacity(0.6))
                        )
                } else {
                    Circle()
                        .fill(Color(hex: "#D4A574"))
                        .frame(width: 50, height: 50)
                        .overlay(
                            ProgressView()
                                .tint(.white)
                        )
                }
            }
            
            // User info
            VStack(alignment: .leading, spacing: 4) {
                Text(post.user.username ?? "")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(.white)
                
                HStack(spacing: 6) {
                    Text("Top Critic")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.7))
                    
                    Text("•")
                        .foregroundColor(.white.opacity(0.5))
                    
                    Text("\(post.createdAt, formatter: DateFormatter.feedDateFormatter)")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.7))
                    
                    // Simple mood icon next to timestamp
                    if let mood = post.mood {
                        Text("•")
                            .foregroundColor(.white.opacity(0.5))
                        
                        Image(systemName: mood.icon)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(mood.color.opacity(0.9))
                    }
                }
            }
            
            Spacer()
        }
        .padding(.horizontal, 20)
    }
}
