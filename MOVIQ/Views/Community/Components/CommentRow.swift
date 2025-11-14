import SwiftUI

struct CommentRow: View {
    let comment: CommentModel
    @State private var isLiked = false
    @State private var likeCount: Int
    
    init(comment: CommentModel) {
        self.comment = comment
        _likeCount = State(initialValue: Int.random(in: 30...100))
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                Circle()
                    .fill(Color(hex: "#D4A574").opacity(0.6))
                    .frame(width: 40, height: 40)
                    .overlay(
                        Text(comment.author.username.prefix(1))
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                    )
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(comment.author.username)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(comment.content)
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.9))
                        .lineSpacing(4)
                    
                    // Timestamp with purple badge if applicable
                    HStack(spacing: 8) {
                        Button(action: {
                            isLiked.toggle()
                            likeCount += isLiked ? 1 : -1
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: isLiked ? "heart.fill" : "heart")
                                    .font(.system(size: 14))
                                    .foregroundColor(isLiked ? Color(hex: "#A259FF") : .white.opacity(0.6))
                                
                                Text("\(likeCount)")
                                    .font(.system(size: 13))
                                    .foregroundColor(.white.opacity(0.6))
                            }
                        }
                        
                        Button(action: {}) {
                            Text("Reply")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.white.opacity(0.6))
                        }
                        
                        if comment.content.contains("01:47:22") {
                            Text("@ at 01:47:22")
                                .font(.system(size: 12))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Color(hex: "#A259FF").opacity(0.3))
                                .foregroundColor(Color(hex: "#A259FF"))
                                .cornerRadius(12)
                        }
                    }
                    .padding(.top, 4)
                }
                
                Spacer()
            }
        }
    }
}

struct CommentRow_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            VStack {
                CommentRow(comment: PostModel.mockPosts()[0].comments[0])
                Spacer()
            }
            .padding()
        }
        .previewDevice("iPhone 14")
    }
}
