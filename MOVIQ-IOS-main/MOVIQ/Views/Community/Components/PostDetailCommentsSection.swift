import SwiftUI

struct PostDetailCommentsSection: View {
    let comments: [Comment]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Comments header
            HStack {
                Text("Comments(\(comments.count))")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Button(action: {}) {
                    HStack(spacing: 4) {
                        Text("Relevant")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.7))
                        
                        Image(systemName: "chevron.down")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            
            // Comments list
            ForEach(comments) { comment in
                CommentRow(
                    comment: comment,
                    onLikeToggle: {},
                    onReplyTap: {},
                    onShowReplies: {}
                )
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 100)
    }
}

struct PostDetailCommentsSection_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            ScrollView {
                PostDetailCommentsSection(comments: [Comment.mock])
            }
        }
        .previewDevice("iPhone 14")
    }
}
