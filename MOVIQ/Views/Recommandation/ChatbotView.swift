import SwiftUI

struct ChatbotView: View {
    @StateObject private var viewModel = ChatbotViewModel()
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        ZStack {
            AnimatedBackground()
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Chat Messages
                ScrollViewReader { proxy in
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 12) {
                            if viewModel.messages.isEmpty {
                                // Welcome State
                                VStack(spacing: 20) {
                                    Image(systemName: "bubble.right.fill")
                                        .font(.system(size: 48))
                                        .foregroundColor(.cyan.opacity(0.6))
                                    
                                    Text("Bienvenue dans l'Assistant Cinéma !")
                                        .font(.headline)
                                        .foregroundColor(.white)
                                        .multilineTextAlignment(.center)
                                    
                                    Text("Pose-moi des questions sur les films ou demande des recommandations")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.7))
                                        .multilineTextAlignment(.center)
                                    
                                    // Quick Questions
                                    VStack(alignment: .leading, spacing: 12) {
                                        Text("Quick questions")
                                            .font(.subheadline.bold())
                                            .foregroundColor(.white.opacity(0.9))
                                            .padding(.horizontal)
                                        
                                        VStack(spacing: 8) {
                                            ForEach(viewModel.getQuickQuestions(), id: \.self) { question in
                                                QuickQuestionButton(
                                                    question: question,
                                                    action: { viewModel.sendQuickQuestion(question) }
                                                )
                                            }
                                        }
                                        .padding()
                                    }
                                    .background(.ultraThinMaterial)
                                    .cornerRadius(14)
                                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.12), lineWidth: 0.5))
                                }
                                .frame(maxHeight: .infinity)
                                .padding()
                            } else {
                                // Messages
                                VStack(alignment: .leading, spacing: 12) {
                                    ForEach(viewModel.messages) { message in
                                        ChatBubble(message: message)
                                            .id(message.id)
                                    }
                                }
                                .padding()
                                
                                Spacer()
                                    .frame(height: 10)
                                    .id("end")
                            }
                        }
                        .onChange(of: viewModel.messages.count) { _ in
                            withAnimation {
                                proxy.scrollTo("end", anchor: .bottom)
                            }
                        }
                    }
                    .padding(.bottom, 110)
                }
                
                // Input Area
                VStack(spacing: 12) {
                    // Movie Suggestions (if any)
                    if !viewModel.suggestedMovies.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(viewModel.suggestedMovies.prefix(3), id: \.id) { movie in
                                    ChatMovieCard(movie: movie)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    // Input Field with Voice Button
                    HStack(spacing: 10) {
                        TextField(
                            "Ask a question...",
                            text: $viewModel.inputText
                        )
                        .focused($isTextFieldFocused)
                        .padding(10)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color.white.opacity(0.04)))
                        .foregroundColor(.white)
                        
                        Button(action: {
                            // TODO: Implement voice input
                        }) {
                            Image(systemName: "mic.fill")
                                .font(.system(size: 16))
                                .foregroundColor(.white.opacity(0.6))
                                .padding(8)
                                .background(RoundedRectangle(cornerRadius: 8).fill(Color.white.opacity(0.05)))
                        }
                        
                        Button(action: {
                            viewModel.sendMessage(viewModel.inputText)
                            isTextFieldFocused = false
                        }) {
                            Image(systemName: viewModel.isLoading ? "hourglass" : "arrow.up.circle.fill")
                                .font(.system(size: 20))
                                .foregroundColor(.white)
                                .padding(8)
                                .background(RoundedRectangle(cornerRadius: 8).fill(Color.cyan.opacity(0.18)))
                        }
                        .disabled(viewModel.inputText.trimmingCharacters(in: .whitespaces).isEmpty || viewModel.isLoading)
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    .cornerRadius(14)
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.08), lineWidth: 0.5))
                    
                    // Clear Button
                    if !viewModel.messages.isEmpty {
                        Button(action: { viewModel.clearChat() }) {
                            Text("Nouvelle conversation")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.6))
                        }
                    }
                }
                .padding()
                .background(Color.black.opacity(0.3))
            }
        }
        .navigationTitle("Assistant Cinéma")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Chat Bubble
struct ChatBubble: View {
    let message: ChatMessage
    
    var body: some View {
        VStack(alignment: message.isFromUser ? .trailing : .leading, spacing: 8) {
            // Message Text
            Text(message.content)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(
                    message.isFromUser ?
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
                .foregroundColor(message.isFromUser ? .white : .white)
                .cornerRadius(12)
                .frame(maxWidth: 280, alignment: message.isFromUser ? .trailing : .leading)
            
            // Movie Suggestions
            if let movies = message.movieSuggestions, !movies.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(movies.prefix(3), id: \.id) { movie in
                            ChatMovieCard(movie: movie)
                        }
                    }
                }
                .frame(maxWidth: 280)
            }
        }
        .frame(maxWidth: .infinity, alignment: message.isFromUser ? .trailing : .leading)
    }
}

// MARK: - Quick Question Button
struct QuickQuestionButton: View {
    let question: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: "sparkles")
                    .font(.caption)
                    .foregroundColor(.cyan)
                
                Text(question)
                    .font(.caption)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                
                Spacer()
                
                Image(systemName: "arrow.right")
                    .font(.caption2)
                    .foregroundColor(.cyan.opacity(0.6))
            }
            .padding()
            .background(Color.white.opacity(0.05))
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.cyan.opacity(0.3), lineWidth: 1)
            )
        }
    }
}

// MARK: - Movie Card in Chat
struct ChatMovieCard: View {
    let movie: Movie
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let posterUrl = movie.posterUrl, let url = URL(string: posterUrl) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 80, height: 120)
                            .cornerRadius(8)
                            .clipped()
                    case .empty:
                        ProgressView()
                            .frame(width: 80, height: 120)
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(8)
                    @unknown default:
                        Image(systemName: "film")
                            .frame(width: 80, height: 120)
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(8)
                    }
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(movie.title)
                    .font(.caption2)
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .frame(width: 80)
                
                HStack(spacing: 2) {
                    Image(systemName: "star.fill")
                        .font(.caption2)
                        .foregroundColor(.yellow)
                    
                    Text(String(format: "%.1f", movie.rating))
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.8))
                }
            }
        }
        .padding(8)
        .background(Color.white.opacity(0.08))
        .cornerRadius(8)
    }
}

// MARK: - Typing Indicator Dot
struct DotView: View {
    @State private var scale: CGFloat = 0.5
    let delay: Double
    
    init(delay: Double = 0) {
        self.delay = delay
    }
    
    var body: some View {
        Circle()
            .frame(width: 6, height: 6)
            .scaleEffect(scale)
            .foregroundColor(.white.opacity(0.8))
            .onAppear {
                withAnimation(Animation.easeInOut(duration: 0.6).repeatForever().delay(delay)) {
                    self.scale = 1.2
                }
            }
    }
}

#Preview {
    NavigationStack {
        ChatbotView()
    }
}
