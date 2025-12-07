import SwiftUI

struct AICharacterHubView: View {
    @StateObject private var viewModel = AICharacterHubViewModel()
    
    var body: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 16) {
                createCharacterButton
                
                content
                
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 24)
        }
        .navigationTitle("AI Characters")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.loadChats()
        }
    }
    
    private var createCharacterButton: some View {
        NavigationLink(destination: CreateAICharacterView()) {
            HStack(spacing: 10) {
                Image(systemName: "person.crop.circle.badge.plus")
                    .font(.system(size: 18, weight: .semibold))
                Text("Create AI Character")
                    .font(.system(size: 16, weight: .semibold))
                Spacer()
            }
            .padding()
            .background(
                LinearGradient(
                    colors: [Color(hex: "#8B5CF6"), Color(hex: "#6D28D9")],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(20)
            .foregroundColor(.white)
        }
    }
    
    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading {
            Spacer()
            ProgressView()
                .tint(.white)
                .frame(maxWidth: .infinity, alignment: .center)
            Spacer()
        } else if let error = viewModel.errorMessage {
            Spacer()
            VStack(spacing: 12) {
                Text(error)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                Button("Retry") {
                    viewModel.loadChats()
                }
                .buttonStyle(.borderedProminent)
            }
            .frame(maxWidth: .infinity)
            Spacer()
        } else if viewModel.chats.isEmpty {
            Spacer()
            Text("No chats yet. Create your first AI character to start chatting!")
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
            Spacer()
        } else {
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.chats) { chat in
                        NavigationLink(destination: AICharacterChatView(characterId: chat.character.id)) {
                            AiCharacterChatRow(item: chat)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.top, 8)
            }
        }
    }
}

struct AiCharacterChatRow: View {
    let item: AiCharacterChatListItem
    
    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            // Character Avatar
            if let avatarUrl = item.character.fullAvatarUrl,
               let url = URL(string: avatarUrl) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray.opacity(0.3)
                }
                .frame(width: 50, height: 50)
                .clipShape(Circle())
            } else {
                Circle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 50, height: 50)
                    .overlay(
                        Image(systemName: "person.fill")
                            .foregroundColor(.white.opacity(0.5))
                    )
            }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(item.character.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    if let dateString = item.lastMessageAt, !dateString.isEmpty {
                        Text(formatDate(dateString))
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.6))
                    }
                }
                
                if let last = item.lastMessage, !last.isEmpty {
                    Text(last)
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.7))
                        .lineLimit(1)
                        .truncationMode(.tail)
                } else {
                    Text(item.character.sourceMedia)
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.5))
                }
            }
        }
        .padding(14)
        .background(Color.white.opacity(0.06))
        .cornerRadius(16)
    }
    
    private func formatDate(_ dateString: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        
        if let date = formatter.date(from: dateString) {
            let relativeFormatter = RelativeDateTimeFormatter()
            relativeFormatter.unitsStyle = .abbreviated
            return relativeFormatter.localizedString(for: date, relativeTo: Date())
        }
        
        // Fallback to simple date
        if dateString.count >= 16 {
            return String(dateString.prefix(16)).replacingOccurrences(of: "T", with: " ")
        }
        return dateString
    }
}
