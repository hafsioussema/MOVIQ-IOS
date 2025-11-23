import SwiftUI

struct CommentRow: View {
    let comment: Comment
    let onLikeToggle: () -> Void
    let onReplyTap: () -> Void
    let onShowReplies: () -> Void
    var onDelete: (() -> Void)? = nil
    var onEdit: ((String) -> Void)? = nil
    
    @State private var showActionSheet = false
    @State private var showEditSheet = false
    @State private var editedContent = ""
    
    private var currentUserId: String? {
        AuthService.shared.getUserId()
    }
    
    private var canModify: Bool {
        guard let userId = currentUserId else { return false }
        return userId == comment.user.id
    }
    
    private var avatarURL: URL? {
        if let avatar = comment.user.avatar {
            return URL(string: APIService.shared.baseURL + "/uploads/" + avatar)
        } else {
            let gender = comment.user.gender ?? "boy"
            let username = comment.user.username ?? "user"
            let base = gender == "girl" ? "https://avatar.iran.liara.run/public/girl" : "https://avatar.iran.liara.run/public/boy"
            return URL(string: "\(base)?username=\(username)")
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                // Avatar
                AsyncImage(url: avatarURL) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 40, height: 40)
                            .clipShape(Circle())
                    } else if phase.error != nil {
                        Circle()
                            .fill(Color(hex: "#D4A574").opacity(0.6))
                            .frame(width: 40, height: 40)
                            .overlay(
                                Image(systemName: "person.fill")
                                    .font(.system(size: 16))
                                    .foregroundColor(.white.opacity(0.6))
                            )
                    } else {
                        Circle()
                            .fill(Color(hex: "#D4A574").opacity(0.6))
                            .frame(width: 40, height: 40)
                            .overlay(
                                ProgressView()
                                    .tint(.white)
                            )
                    }
                }
                
                // Content section
                VStack(alignment: .leading, spacing: 6) {
                    Text(comment.user.username ?? "Unknown")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(comment.content)
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.9))
                        .lineSpacing(4)
                }
                
                Spacer()
                
                // More options button (show only if user owns the comment)
                if canModify {
                    Button(action: {
                        showActionSheet = true
                    }) {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 16))
                            .foregroundColor(.white.opacity(0.6))
                            .frame(width: 28, height: 28)
                    }
                    .actionSheet(isPresented: $showActionSheet) {
                        ActionSheet(
                            title: Text("Comment Options"),
                            buttons: [
                                .default(Text("Edit")) {
                                    editedContent = comment.content
                                    showEditSheet = true
                                },
                                .destructive(Text("Delete")) {
                                    onDelete?()
                                },
                                .cancel()
                            ]
                        )
                    }
                    .sheet(isPresented: $showEditSheet) {
                        EditCommentSheet(
                            content: $editedContent,
                            onSave: {
                                onEdit?(editedContent)
                                showEditSheet = false
                            },
                            onCancel: {
                                showEditSheet = false
                            }
                        )
                    }
                }
            }
            
            HStack(spacing: 16) {
                // Like button
                Button(action: onLikeToggle) {
                    HStack(spacing: 4) {
                        Image(systemName: comment.isLiked == true ? "heart.fill" : "heart")
                            .font(.system(size: 14))
                            .foregroundColor(comment.isLiked == true ? Color(hex: "#A259FF") : .white.opacity(0.6))
                        
                        if comment.likesCount > 0 {
                            Text("\(comment.likesCount)")
                                .font(.system(size: 13))
                                .foregroundColor(.white.opacity(0.6))
                        }
                    }
                }
                
                // Reply button
                Button(action: onReplyTap) {
                    Text("Reply")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                }
                
                // View replies button (if replies exist)
                if comment.repliesCount > 0 {
                    Button(action: onShowReplies) {
                        HStack(spacing: 4) {
                            Image(systemName: "bubble.left")
                                .font(.system(size: 12))
                            Text("\(comment.repliesCount) \(comment.repliesCount == 1 ? "reply" : "replies")")
                                .font(.system(size: 13, weight: .medium))
                        }
                        .foregroundColor(Color(hex: "#A259FF"))
                    }
                }
                
                Spacer()
                
                // Timestamp
                Text(comment.createdAt, formatter: DateFormatter.feedDateFormatter)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.5))
            }
            .padding(.top, 4)
        }
    }
}

// Edit Comment Sheet
struct EditCommentSheet: View {
    @Binding var content: String
    let onSave: () -> Void
    let onCancel: () -> Void
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 20) {
                    TextEditor(text: $content)
                        .frame(minHeight: 150)
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(12)
                        .foregroundColor(.white)
                        .scrollContentBackground(.hidden)
                }
                .padding()
            }
            .navigationTitle("Edit Comment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        onCancel()
                    }
                    .foregroundColor(.white)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        onSave()
                    }
                    .foregroundColor(Color(hex: "#D4A574"))
                }
            }
            .toolbarBackground(Color.black.opacity(0.95), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }
}

struct CommentRow_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            VStack {
                CommentRow(
                    comment: Comment.mock,
                    onLikeToggle: {},
                    onReplyTap: {},
                    onShowReplies: {}
                )
                Spacer()
            }
            .padding()
        }
        .previewDevice("iPhone 14")
    }
}
