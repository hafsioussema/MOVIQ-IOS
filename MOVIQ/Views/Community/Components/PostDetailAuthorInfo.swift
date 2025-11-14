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
            
        }
        .padding(.horizontal, 20)
    }
}

struct PostDetailAuthorInfo_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            VStack {
                PostDetailAuthorInfo(post: PostModel.mockPosts()[0])
                Spacer()
            }
        }
        .previewDevice("iPhone 14")
    }
}
