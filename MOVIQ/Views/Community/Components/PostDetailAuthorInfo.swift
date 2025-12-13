import SwiftUI

struct PostDetailAuthorInfo: View {
    let post: Post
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
        return userId == post.user.id
    }
    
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
            
            // More options button (show only if user owns the post)
            if canModify {
                Button(action: {
                    showActionSheet = true
                }) {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                        .frame(width: 32, height: 32)
                }
                .actionSheet(isPresented: $showActionSheet) {
                    ActionSheet(
                        title: Text("Post Options"),
                        buttons: [
                            .default(Text("Edit")) {
                                editedContent = post.content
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
                    EditPostSheet(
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
        .padding(.horizontal, 20)
    }
}

// Edit Post Sheet
struct EditPostSheet: View {
    @Binding var content: String
    let onSave: () -> Void
    let onCancel: () -> Void
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 20) {
                    TextEditor(text: $content)
                        .frame(minHeight: 200)
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(12)
                        .foregroundColor(.white)
                        .scrollContentBackground(.hidden)
                }
                .padding()
            }
            .navigationTitle("Edit Post")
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
