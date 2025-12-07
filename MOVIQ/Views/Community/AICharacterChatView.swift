import SwiftUI

struct AICharacterChatView: View {
    let characterId: String
    @StateObject private var viewModel = AICharacterChatViewModel()
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        ZStack {
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                ScrollViewReader { proxy in
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 20) {
                            ForEach(viewModel.messages) { message in
                                AiCharacterChatBubble(
                                    message: message,
                                    character: viewModel.character,
                                    user: viewModel.currentUser
                                )
                                .id(message.id)
                            }
                            
                            if viewModel.isTyping {
                                HStack(alignment: .bottom, spacing: 8) {
                                    // Character Avatar
                                    if let avatarUrl = viewModel.character?.fullAvatarUrl,
                                       let url = URL(string: avatarUrl) {
                                        AsyncImage(url: url) { image in
                                            image.resizable().aspectRatio(contentMode: .fill)
                                        } placeholder: {
                                            Color.gray.opacity(0.3)
                                        }
                                        .frame(width: 32, height: 32)
                                        .clipShape(Circle())
                                    } else {
                                        Circle()
                                            .fill(Color.gray.opacity(0.3))
                                            .frame(width: 32, height: 32)
                                            .overlay(Image(systemName: "person.fill").foregroundColor(.white.opacity(0.5)))
                                    }
                                    
                                    HStack(spacing: 6) {
                                        DotView(delay: 0)
                                        DotView(delay: 0.2)
                                        DotView(delay: 0.4)
                                    }
                                    .padding(12)
                                    .background(Color.white.opacity(0.1))
                                    .cornerRadius(16)
                                    .cornerRadius(4, corners: .bottomLeft)
                                }
                                .id("typing")
                            }
                            
                            // Invisible anchor at the bottom
                            Color.clear
                                .frame(height: 1)
                                .id("bottom")
                        }
                        .padding()
                    }
                    .onChange(of: viewModel.messages.count) { _ in
                        withAnimation {
                            proxy.scrollTo("bottom", anchor: .bottom)
                        }
                    }
                    .onChange(of: viewModel.isTyping) { isTyping in
                        if isTyping {
                            withAnimation {
                                proxy.scrollTo("bottom", anchor: .bottom)
                            }
                        }
                    }
                    .onAppear {
                        // Scroll to bottom when view appears
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            withAnimation {
                                proxy.scrollTo("bottom", anchor: .bottom)
                            }
                        }
                    }
                }
                
                HStack(spacing: 10) {
                    TextField(
                        "",
                        text: $viewModel.inputText,
                        prompt: Text("Type a message ...").foregroundColor(.white.opacity(0.7))
                    )
                    .focused($isTextFieldFocused)
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 20).fill(Color.white.opacity(0.08)))
                    .foregroundColor(.white)
                    .submitLabel(.send)
                    .onSubmit {
                        viewModel.sendMessage()
                        isTextFieldFocused = false
                    }
                    
                    Button(action: {
                        viewModel.sendMessage()
                        isTextFieldFocused = false
                    }) {
                        Image(systemName: "arrow.up")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 36, height: 36)
                            .background(
                                viewModel.inputText.trimmingCharacters(in: .whitespaces).isEmpty ?
                                    LinearGradient(
                                        colors: [Color.gray.opacity(0.5), Color.gray.opacity(0.5)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ) :
                                    LinearGradient(
                                        colors: [Color(hex: "#8B5CF6"), Color(hex: "#6D28D9")],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                            )
                            .clipShape(Circle())
                    }
                    .disabled(viewModel.inputText.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                .padding()
                .background(Color.black.opacity(0.3))
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                HStack(spacing: 8) {
                    if let avatarUrl = viewModel.character?.fullAvatarUrl,
                       let url = URL(string: avatarUrl) {
                        AsyncImage(url: url) { image in
                            image.resizable().aspectRatio(contentMode: .fill)
                        } placeholder: {
                            Color.gray.opacity(0.3)
                        }
                        .frame(width: 32, height: 32)
                        .clipShape(Circle())
                    } else {
                        Circle()
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: 32, height: 32)
                            .overlay(Image(systemName: "person.fill").foregroundColor(.white.opacity(0.5)))
                    }
                    
                    Text(viewModel.character?.name ?? "AI Character")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
        }
        .task {
            await viewModel.initialize(characterId: characterId)
        }
    }
}

struct AiCharacterChatBubble: View {
    let message: AiCharacterChatMessage
    let character: AiCharacter?
    let user: UserProfile?
    
    var body: some View {
        let isFromUser = message.role == "user"
        
        HStack(alignment: .bottom, spacing: 8) {
            if isFromUser {
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("You")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.6))
                        .padding(.trailing, 4)
                    
                    Text(message.content)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(
                            LinearGradient(
                                colors: [Color(hex: "#8B5CF6"), Color(hex: "#6D28D9")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .foregroundColor(.white)
                        .cornerRadius(16)
                        .cornerRadius(4, corners: .topRight)
                }
                
                // User Avatar
                if let avatar = user?.avatar, let url = URL(string: APIService.shared.baseURL + "/uploads/" + avatar) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .empty:
                            Color.gray.opacity(0.3)
                        case .success(let image):
                            image.resizable().aspectRatio(contentMode: .fill)
                        case .failure:
                            Color.gray.opacity(0.3)
                                .overlay(Image(systemName: "person.fill").foregroundColor(.white.opacity(0.5)))
                        @unknown default:
                            Color.gray.opacity(0.3)
                        }
                    }
                    .frame(width: 32, height: 32)
                    .clipShape(Circle())
                } else {
                    Circle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 32, height: 32)
                        .overlay(Image(systemName: "person.fill").foregroundColor(.white.opacity(0.5)))
                }
            } else {
                // Character Avatar
                if let avatarUrl = character?.fullAvatarUrl, let url = URL(string: avatarUrl) {
                    AsyncImage(url: url) { image in
                        image.resizable().aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Color.gray.opacity(0.3)
                    }
                    .frame(width: 32, height: 32)
                    .clipShape(Circle())
                } else {
                    Circle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 32, height: 32)
                        .overlay(Image(systemName: "person.fill").foregroundColor(.white.opacity(0.5)))
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(character?.name ?? "AI")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.6))
                        .padding(.leading, 4)
                    
                    Text(message.content)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color.white.opacity(0.1))
                        .foregroundColor(.white)
                        .cornerRadius(16)
                        .cornerRadius(4, corners: .topLeft)
                }
                
                Spacer()
            }
        }
    }
}
