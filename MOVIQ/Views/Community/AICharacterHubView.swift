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
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.character.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                Text(item.character.sourceMedia)
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.7))
                if let last = item.lastMessage, !last.isEmpty {
                    Text(last)
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.85))
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
            }
            Spacer()
            if let dateString = item.lastMessageAt, !dateString.isEmpty {
                Text(String(dateString.prefix(16)))
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.6))
            }
        }
        .padding(14)
        .background(Color.white.opacity(0.06))
        .cornerRadius(20)
    }
}
