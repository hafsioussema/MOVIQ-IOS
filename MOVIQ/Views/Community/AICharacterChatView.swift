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
                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(viewModel.messages) { message in
                                AiCharacterChatBubble(message: message)
                                    .id(message.id)
                            }
                            
                            if viewModel.isTyping {
                                HStack {
                                    HStack(spacing: 6) {
                                        DotView(delay: 0)
                                        DotView(delay: 0.2)
                                        DotView(delay: 0.4)
                                    }
                                    .padding(10)
                                    .background(Color.white.opacity(0.1))
                                    .cornerRadius(12)
                                    Spacer()
                                }
                                .id("typing")
                            }
                        }
                        .padding()
                    }
                    .onChange(of: viewModel.messages.count) { _ in
                        withAnimation {
                            proxy.scrollTo("typing", anchor: .bottom)
                        }
                    }
                }
                
                HStack(spacing: 10) {
                    TextField(
                        "Type a message...",
                        text: $viewModel.inputText
                    )
                    .focused($isTextFieldFocused)
                    .padding(10)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color.white.opacity(0.04)))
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
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.white)
                            .padding(8)
                            .background(RoundedRectangle(cornerRadius: 8).fill(Color.cyan.opacity(0.18)))
                    }
                    .disabled(viewModel.inputText.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                .padding()
                .background(Color.black.opacity(0.3))
            }
        }
        .navigationTitle("AI Character")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.initialize(characterId: characterId)
        }
    }
}

struct AiCharacterChatBubble: View {
    let message: AiCharacterChatMessage
    
    var body: some View {
        let isFromUser = message.role == "user"
        
        VStack(alignment: isFromUser ? .trailing : .leading, spacing: 8) {
            Text(message.content)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(
                    isFromUser ?
                        LinearGradient(
                            colors: [.cyan, .blue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ) :
                        LinearGradient(
                            colors: [.white.opacity(0.1), .white.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                )
                .foregroundColor(.white)
                .cornerRadius(12)
                .frame(maxWidth: 280, alignment: isFromUser ? .trailing : .leading)
        }
        .frame(maxWidth: .infinity, alignment: isFromUser ? .trailing : .leading)
    }
}
