import SwiftUI

struct PostDetailAuthorInfo: View {
    let post: PostModel
    
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color(hex: "#D4A574"))
                .frame(width: 50, height: 50)
                .overlay(
                    Text(post.author.username.prefix(1))
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(post.author.username)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(.white)
                
                HStack(spacing: 6) {
                    Text("Top Critic")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.7))
                    
                    Text("•")
                        .foregroundColor(.white.opacity(0.5))
                    
                    Text("\(post.timestamp, formatter: DateFormatter.feedDateFormatter)")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.7))
                }
            }
            
            Spacer()
            
            // Badge
            Text("Thought-provoking")
                .font(.system(size: 12, weight: .medium))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color(hex: "#2E5266").opacity(0.6))
                .foregroundColor(Color(hex: "#6FA8C8"))
                .cornerRadius(12)
        }
        .padding(.horizontal, 20)
    }
}
