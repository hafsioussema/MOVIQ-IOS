import SwiftUI

struct AIHighlightCarousel: View {
    let title: String
    let posts: [Post]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                
                Spacer()
                
                // AI Badge
                HStack(spacing: 4) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 10))
                    Text("AI")
                        .font(.system(size: 11, weight: .bold))
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    LinearGradient(
                        colors: [Color(hex: "#A259FF").opacity(0.3), Color(hex: "#7B2CBF").opacity(0.3)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .foregroundColor(Color(hex: "#A259FF"))
                .cornerRadius(10)
            }
            .padding(.horizontal, 20)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(posts.prefix(5)) { post in
                        MiniPostCard(post: post)
                    }
                }
                .padding(.horizontal, 20)
            }
        }
        .padding(.vertical, 12)
    }
}

struct AIHighlightCarousel_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            ScrollView {
                AIHighlightCarousel(title: "Matching your mood", posts: [Post.mock, Post.mock, Post.mock])
            }
        }
        .previewDevice("iPhone 14")
    }
}
