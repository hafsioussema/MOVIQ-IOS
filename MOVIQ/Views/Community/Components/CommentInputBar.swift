import SwiftUI

struct CommentInputBar: View {
    @Binding var commentText: String
    let onSend: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Color.white.opacity(0.1))
                .frame(height: 1)
            
            HStack(spacing: 12) {
                TextField("", text: $commentText)
                    .placeholder(when: commentText.isEmpty) {
                        Text("Add a comment...")
                            .foregroundColor(.white.opacity(0.4))
                            .font(.system(size: 15))
                    }
                    .foregroundColor(.white)
                    .font(.system(size: 15))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color(hex: "#2A2232").opacity(0.6))
                    .cornerRadius(25)
                
                Button(action: {}) {
                    Image(systemName: "face.smiling")
                        .font(.system(size: 22))
                        .foregroundColor(.white.opacity(0.7))
                }
                
                Button(action: {}) {
                    Image(systemName: "paperclip")
                        .font(.system(size: 22))
                        .foregroundColor(.white.opacity(0.7))
                }
                
                Button(action: onSend) {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                        .frame(width: 50, height: 50)
                        .background(
                            LinearGradient(
                                colors: [Color(hex: "#A259FF"), Color(hex: "#7B2CBF")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .clipShape(Circle())
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(hex: "#1C1825").opacity(0.95))
        }
    }
}

struct CommentInputBar_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            VStack {
                Spacer()
                CommentInputBar(commentText: .constant(""), onSend: {})
            }
        }
        .previewDevice("iPhone 14")
    }
}
