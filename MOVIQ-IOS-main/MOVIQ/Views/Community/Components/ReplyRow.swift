import SwiftUI

struct ReplyRow: View {
    let reply: CommentReply
    let onLikeToggle: () -> Void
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
        return userId == reply.user.id
    }
    
    private var avatarURL: URL? {
        if let avatar = reply.user.avatar {
            return URL(string: APIService.shared.baseURL + "/uploads/" + avatar)
        } else {
            let gender = reply.user.gender ?? "boy"
            let username = reply.user.username ?? "user"
            let base = gender == "girl" ? "https://avatar.iran.liara.run/public/girl" : "https://avatar.iran.liara.run/public/boy"
            return URL(string: "\(base)?username=\(username)")
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                // Avatar (smaller for replies)
                AsyncImage(url: avatarURL) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 32, height: 32)
                            .clipShape(Circle())
                    } else if phase.error != nil {
                        Circle()
                            .fill(Color(hex: "#8B7355").opacity(0.5))
                            .frame(width: 32, height: 32)
                            .overlay(
                                Image(systemName: "person.fill")
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.6))
                            )
                    } else {
                        Circle()
                            .fill(Color(hex: "#8B7355").opacity(0.5))
                            .frame(width: 32, height: 32)
                            .overlay(
                                ProgressView()
                                    .tint(.white)
                            )
                    }
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(reply.user.username ?? "Unknown")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white.opacity(0.95))
                    
                    Text(reply.content)
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.85))
                        .lineSpacing(3)
                }
                
                Spacer()
                
                // More options button (show only if user owns the reply)
                if canModify {
                    Button(action: {
                        showActionSheet = true
                    }) {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.5))
                            .frame(width: 24, height: 24)
                    }
                    .actionSheet(isPresented: $showActionSheet) {
                        ActionSheet(
                            title: Text("Reply Options"),
                            buttons: [
                                .default(Text("Edit")) {
                                    editedContent = reply.content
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
                        EditReplySheet(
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
            
            // Actions: Like and Timestamp
            HStack(spacing: 16) {
                // Like button
                Button(action: onLikeToggle) {
                    HStack(spacing: 4) {
                        Image(systemName: reply.isLiked == true ? "heart.fill" : "heart")
                            .font(.system(size: 13))
                            .foregroundColor(reply.isLiked == true ? Color(hex: "#A259FF") : .white.opacity(0.5))
                        
                        if reply.likesCount > 0 {
                            Text("\(reply.likesCount)")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.5))
                        }
                    }
                }
                
                Spacer()
                
                // Timestamp
                Text(reply.createdAt, formatter: DateFormatter.feedDateFormatter)
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.4))
            }
            .padding(.top, 4)
        }
        .padding(.leading, 20) // Indent replies
    }
}

// Edit Reply Sheet
struct EditReplySheet: View {
    @Binding var content: String
    let onSave: () -> Void
    let onCancel: () -> Void
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 20) {
                    TextEditor(text: $content)
                        .frame(minHeight: 120)
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(12)
                        .foregroundColor(.white)
                        .scrollContentBackground(.hidden)
                }
                .padding()
            }
            .navigationTitle("Edit Reply")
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

struct ReplyRow_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            VStack {
                ReplyRow(
                    reply: CommentReply.mock,
                    onLikeToggle: {}
                )
                Spacer()
            }
            .padding()
        }
        .previewDevice("iPhone 14")
    }
}
