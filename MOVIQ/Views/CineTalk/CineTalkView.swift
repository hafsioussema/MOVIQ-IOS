import SwiftUI

struct CineTalkView: View {
    @StateObject private var viewModel: CineTalkViewModel
    @Environment(\.presentationMode) var presentationMode
    
    init(movieId: String? = nil, movieTitle: String? = nil) {
        _viewModel = StateObject(wrappedValue: CineTalkViewModel(movieId: movieId, movieTitle: movieTitle))
    }
    
    var body: some View {
        ZStack {
            AuroraBackground()
                .ignoresSafeArea()
            
            if let character = viewModel.selectedCharacter {
                ChatView(viewModel: viewModel, character: character) {
                    viewModel.clearSelection()
                }
            } else {
                CharacterSelectionView(viewModel: viewModel) {
                    presentationMode.wrappedValue.dismiss()
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .tabBar)
    }
}

struct CharacterSelectionView: View {
    @ObservedObject var viewModel: CineTalkViewModel
    var onBack: () -> Void
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Button(action: onBack) {
                    Image(systemName: "arrow.left")
                        .foregroundColor(.white)
                        .font(.title2)
                }
                Spacer()
                Text("Cine-Talk")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                Spacer()
                // Placeholder for balance
                Image(systemName: "arrow.left").opacity(0)
            }
            .padding()
            
            Text(viewModel.movieTitle != nil ? "Chat about \(viewModel.movieTitle!)" : "Choose a Character")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .padding(.horizontal)
            
            Text(viewModel.movieTitle != nil 
                 ? "Chat with the cast and crew of this film."
                 : "Chat with your favorite movie icons powered by AI.")
                .font(.subheadline)
                .foregroundColor(.gray)
                .padding(.horizontal)
                .padding(.bottom)
            
            if viewModel.isLoading && viewModel.characters.isEmpty {
                Spacer()
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .red))
                    .scaleEffect(1.5)
                    .frame(maxWidth: .infinity)
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(viewModel.characters) { character in
                            CharacterCard(character: character) {
                                viewModel.selectCharacter(character)
                            }
                        }
                    }
                    .padding()
                }
            }
        }
    }
}

struct CharacterCard: View {
    let character: CineTalkCharacter
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                AsyncImage(url: URL(string: character.avatarUrl)) { image in
                    image.resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray
                }
                .frame(width: 70, height: 70)
                .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(character.name)
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        if let role = character.role {
                            Text(role)
                                .font(.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(role == "Director" ? Color.purple : Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(8)
                        }
                    }
                    
                    if let characterName = character.character {
                        Text("as \(characterName)")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    
                    Text(character.movieTitle ?? character.movie ?? "")
                        .font(.subheadline)
                        .foregroundColor(Color(hex: "E50914"))
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
            }
            .padding()
            .background(Color(hex: "1F1F1F"))
            .cornerRadius(16)
        }
    }
}

struct ChatView: View {
    @ObservedObject var viewModel: CineTalkViewModel
    let character: CineTalkCharacter
    let onBack: () -> Void
    @State private var inputText: String = ""
    @FocusState private var isTextFieldFocused: Bool
    @StateObject private var voiceManager = VoiceManager()
    @State private var autoPlayVoice = true
    @State private var gradientOffset: CGFloat = 0
    
    var body: some View {
        ZStack {
            // Standard Aurora Background
            AuroraBackground()
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                chatHeader
                messagesView
                voiceRecordingIndicator
                inputArea
            }
        }
        .background(Color.clear) // Unified background handled by ZStack
        .alert("Voice Error", isPresented: .constant(voiceManager.errorMessage != nil)) {
            Button("OK") {
                voiceManager.errorMessage = nil
            }
        } message: {
            Text(voiceManager.errorMessage ?? "")
        }
    }
    
    // MARK: - Background
    private var animatedBackground: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color(hex: "0F0C29"),
                Color(hex: "302B63"),
                Color(hex: "24243e"),
                Color(hex: "1a1a2e")
            ]),
            startPoint: UnitPoint(x: gradientOffset, y: gradientOffset),
            endPoint: UnitPoint(x: gradientOffset + 1, y: gradientOffset + 1)
        )
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.linear(duration: 8).repeatForever(autoreverses: true)) {
                gradientOffset = 1
            }
        }
    }
    
    private var backgroundGradient: some View {
        LinearGradient(
            gradient: Gradient(colors: [Color(hex: "141414"), Color.black]),
            startPoint: .top,
            endPoint: .bottom
        )
    }
    
    // MARK: - Header
    private var chatHeader: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(hex: "1F1F1F").opacity(0.95),
                    Color(hex: "141414").opacity(0.95)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            
            HStack(spacing: 16) {
                backButton
                characterInfo
                Spacer()
                voiceToggleButton
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
        }
        .frame(height: 80)
    }
    
    private var backButton: some View {
        Button(action: {
            voiceManager.stopSpeaking()
            voiceManager.stopRecording()
            onBack()
        }) {
            Image(systemName: "chevron.left")
                .foregroundColor(.white)
                .font(.system(size: 20, weight: .semibold))
                .frame(width: 40, height: 40)
                .background(Color.white.opacity(0.1))
                .clipShape(Circle())
                .shadow(color: Color.black.opacity(0.2), radius: 4, x: 0, y: 2)
        }
    }
    
    private var characterInfo: some View {
        HStack(spacing: 12) {
            characterAvatar
            characterNameView
        }
    }
    
    private var characterAvatar: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "E50914").opacity(0.3),
                            Color.clear
                        ]),
                        center: .center,
                        startRadius: 0,
                        endRadius: 25
                    )
                )
                .frame(width: 48, height: 48)
            
            AsyncImage(url: URL(string: character.avatarUrl)) { image in
                image.resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                LinearGradient(
                    gradient: Gradient(colors: [Color.gray.opacity(0.3), Color.gray.opacity(0.1)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
            .frame(width: 48, height: 48)
            .clipShape(Circle())
            .overlay(
                Circle()
                    .stroke(LinearGradient(
                        gradient: Gradient(colors: [Color(hex: "E50914"), Color(hex: "FF5A5F")]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ), lineWidth: 2)
            )
        }
        .shadow(color: Color(hex: "E50914").opacity(0.4), radius: 8, x: 0, y: 4)
    }
    
    private var characterNameView: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(character.name)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
            
            HStack(spacing: 6) {
                Circle()
                    .fill(Color.green)
                    .frame(width: 8, height: 8)
                    .shadow(color: Color.green.opacity(0.8), radius: 4, x: 0, y: 2)
                Text(voiceManager.isPlaying ? "Speaking..." : "Active now")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.gray)
            }
        }
    }
    
    private var voiceToggleButton: some View {
        Button(action: {
            autoPlayVoice.toggle()
            if !autoPlayVoice {
                voiceManager.stopSpeaking()
            }
        }) {
            Image(systemName: autoPlayVoice ? "speaker.wave.2.fill" : "speaker.slash.fill")
                .foregroundColor(autoPlayVoice ? Color(hex: "E50914") : .gray)
                .font(.system(size: 18, weight: .semibold))
                .frame(width: 40, height: 40)
                .background(
                    autoPlayVoice ? 
                    Color(hex: "E50914").opacity(0.2) : 
                    Color.white.opacity(0.1)
                )
                .clipShape(Circle())
                .shadow(color: autoPlayVoice ? Color(hex: "E50914").opacity(0.3) : Color.clear, radius: 4, x: 0, y: 2)
        }
    }
    
    // MARK: - Messages
    private var messagesView: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.messages) { message in
                        MessageBubble(
                            message: message,
                            characterAvatarUrl: character.avatarUrl,
                            characterName: character.name,
                            isPlaying: voiceManager.isPlaying && !message.isUser,
                            onPlayVoice: {
                                if !message.isUser {
                                    print("🎤 Speaking message for character: \(character.name), gender: \(character.gender?.description ?? "nil")")
                                    voiceManager.speak(message.text, gender: character.gender)
                                }
                            }
                        )
                        .id(message.id)
                        .transition(
                            .asymmetric(
                                insertion: .scale(scale: 0.8).combined(with: .opacity),
                                removal: .opacity
                            )
                        )
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 8)
            }
            .onChange(of: viewModel.messages.count) { _ in
                if let lastId = viewModel.messages.last?.id {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                        proxy.scrollTo(lastId, anchor: .bottom)
                    }
                    
                        // Auto-play voice for character responses
                        if let lastMessage = viewModel.messages.last, !lastMessage.isUser, autoPlayVoice {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                print("🎤 Auto-playing message for character: \(character.name), gender: \(character.gender?.description ?? "nil")")
                                voiceManager.speak(lastMessage.text, gender: character.gender)
                            }
                        }
                }
            }
        }
    }
    
    // MARK: - Voice Recording Indicator
    @ViewBuilder
    private var voiceRecordingIndicator: some View {
        if voiceManager.isRecording {
            VStack(spacing: 8) {
                HStack(spacing: 12) {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 12, height: 12)
                        .scaleEffect(voiceManager.isRecording ? 1.3 : 1.0)
                        .shadow(color: Color.red.opacity(0.8), radius: 6, x: 0, y: 0)
                        .animation(
                            Animation.easeInOut(duration: 0.8).repeatForever(autoreverses: true),
                            value: voiceManager.isRecording
                        )
                    
                    Text(voiceManager.recognizedText.isEmpty ? "Listening..." : voiceManager.recognizedText)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.white)
                        .lineLimit(2)
                    
                    Spacer()
                }
                
                HStack(spacing: 3) {
                    ForEach(0..<7) { index in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color.green,
                                        Color(hex: "00FF88")
                                    ]),
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(width: 3, height: CGFloat(6 + index * 3))
                            .opacity(0.7)
                    }
                    
                    Spacer()
                    
                    Text(voiceManager.recognizedText.isEmpty ? "Speak louder" : "Microphone active")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                }
            }
            .padding(12)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(hex: "E50914").opacity(0.9),
                        Color(hex: "FF5A5F").opacity(0.8)
                    ]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(16)
            .padding(.horizontal)
            .shadow(color: Color(hex: "E50914").opacity(0.3), radius: 8, x: 0, y: 4)
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }
    
    // MARK: - Input Area
    private var inputArea: some View {
        VStack(spacing: 0) {
            Divider()
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.1),
                            Color.clear
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            
            HStack(spacing: 12) {
                microphoneButton
                textField
                sendButton
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(hex: "1F1F1F").opacity(0.95),
                        Color(hex: "141414").opacity(0.95)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        }
    }
    
    private var microphoneButton: some View {
        Button(action: {
            if voiceManager.isRecording {
                voiceManager.stopRecording()
            } else {
                voiceManager.startRecording { text in
                    inputText = text
                    isTextFieldFocused = true
                }
            }
        }) {
            ZStack {
                Circle()
                    .fill(
                        voiceManager.isRecording
                        ? RadialGradient(
                            gradient: Gradient(colors: [
                                Color(hex: "E50914"),
                                Color(hex: "FF5A5F")
                            ]),
                            center: .center,
                            startRadius: 0,
                            endRadius: 25
                        )
                        : RadialGradient(
                            gradient: Gradient(colors: [
                                Color(hex: "2B2B2B"),
                                Color(hex: "1F1F1F")
                            ]),
                            center: .center,
                            startRadius: 0,
                            endRadius: 25
                        )
                    )
                    .frame(width: 52, height: 52)
                    .shadow(
                        color: voiceManager.isRecording ? 
                            Color(hex: "E50914").opacity(0.6) : 
                            Color.black.opacity(0.3),
                        radius: voiceManager.isRecording ? 12 : 6,
                        x: 0,
                        y: 4
                    )
                
                Image(systemName: voiceManager.isRecording ? "stop.circle.fill" : "mic.fill")
                    .foregroundColor(.white)
                    .font(.system(size: 22, weight: .semibold))
                    .scaleEffect(voiceManager.isRecording ? 1.1 : 1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: voiceManager.isRecording)
            }
        }
    }
    
    private var textField: some View {
        HStack {
            TextField("Message...", text: $inputText)
                .focused($isTextFieldFocused)
                .disabled(voiceManager.isRecording)
                .foregroundColor(.white)
                .accentColor(Color(hex: "E50914"))
                .font(.system(size: 15))
            
            if !inputText.isEmpty {
                Button(action: {
                    inputText = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray.opacity(0.7))
                        .font(.system(size: 18))
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(hex: "2B2B2B").opacity(0.8))
        .cornerRadius(28)
        .overlay(textFieldBorder)
        .shadow(color: Color.black.opacity(0.3), radius: 4, x: 0, y: 2)
    }
    
    private var textFieldBorder: some View {
        RoundedRectangle(cornerRadius: 28)
            .stroke(
                isTextFieldFocused ? 
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "E50914").opacity(0.5),
                            Color(hex: "FF5A5F").opacity(0.3)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ) : 
                    LinearGradient(
                        gradient: Gradient(colors: [Color.clear]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                lineWidth: isTextFieldFocused ? 1.5 : 0
            )
    }
    
    private var sendButton: some View {
        Button(action: {
            if !inputText.isEmpty {
                viewModel.sendMessage(inputText)
                inputText = ""
            }
        }) {
            ZStack {
                if inputText.isEmpty || viewModel.isLoading {
                    Circle()
                        .fill(
                            RadialGradient(
                                gradient: Gradient(colors: [
                                    Color(hex: "2B2B2B"),
                                    Color(hex: "1F1F1F")
                                ]),
                                center: .center,
                                startRadius: 0,
                                endRadius: 25
                            )
                        )
                        .frame(width: 52, height: 52)
                } else {
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(hex: "E50914"),
                                    Color(hex: "FF5A5F")
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 52, height: 52)
                        .shadow(
                            color: Color(hex: "E50914").opacity(0.5),
                            radius: 12,
                            x: 0,
                            y: 4
                        )
                }
                
                if viewModel.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Image(systemName: "arrow.up")
                        .foregroundColor(.white)
                        .font(.system(size: 20, weight: .bold))
                }
            }
        }
        .disabled(inputText.isEmpty || viewModel.isLoading)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: inputText.isEmpty)
    }
}


struct MessageBubble: View {
    let message: CineTalkMessage
    let characterAvatarUrl: String
    let characterName: String
    let isPlaying: Bool
    let onPlayVoice: () -> Void
    @State private var isVisible = false
    @State private var scale: CGFloat = 0.8
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 10) {
            if !message.isUser {
                // Enhanced Character avatar with glow effect
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                gradient: Gradient(colors: [
                                    Color(hex: "E50914").opacity(0.3),
                                    Color.clear
                                ]),
                                center: .center,
                                startRadius: 0,
                                endRadius: 20
                            )
                        )
                        .frame(width: 40, height: 40)
                    
                    AsyncImage(url: URL(string: characterAvatarUrl)) { image in
                        image.resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Color.gray.opacity(0.3)
                    }
                    .frame(width: 40, height: 40)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(hex: "E50914").opacity(0.5),
                                        Color(hex: "FF5A5F").opacity(0.3)
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )
                }
                .shadow(color: Color(hex: "E50914").opacity(0.4), radius: 6, x: 0, y: 3)
            }
            
            VStack(alignment: message.isUser ? .trailing : .leading, spacing: 4) {
                // Character name for non-user messages
                if !message.isUser {
                    Text(characterName)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.gray.opacity(0.8))
                        .padding(.leading, 4)
                }
                
                // Ultra Enhanced Message bubble with premium styling
                HStack(spacing: 8) {
                    Text(message.text)
                        .font(.system(size: 15))
                        .lineSpacing(4)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(
                            message.isUser
                            ? LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(hex: "E50914"),
                                    Color(hex: "FF5A5F")
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            : LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(hex: "2B2B2B"),
                                    Color(hex: "252525")
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .foregroundColor(.white)
                        .clipShape(
                            ChatBubbleShape(
                                isUser: message.isUser,
                                cornerRadius: 20,
                                smallCornerRadius: 4
                            )
                        )
                        .shadow(
                            color: message.isUser ? 
                                Color(hex: "E50914").opacity(0.4) : 
                                Color.black.opacity(0.3),
                            radius: message.isUser ? 12 : 6,
                            x: 0,
                            y: 4
                        )
                    
                    // Enhanced Voice play button for character messages
                    if !message.isUser {
                        Button(action: onPlayVoice) {
                            ZStack {
                                Circle()
                                    .fill(
                                        isPlaying ?
                                        Color(hex: "E50914").opacity(0.2) :
                                        Color.white.opacity(0.1)
                                    )
                                    .frame(width: 36, height: 36)
                                    .shadow(
                                        color: isPlaying ? 
                                            Color(hex: "E50914").opacity(0.3) : 
                                            Color.clear,
                                        radius: 4,
                                        x: 0,
                                        y: 2
                                    )
                                
                                Image(systemName: isPlaying ? "speaker.wave.2.fill" : "speaker.fill")
                                    .foregroundColor(isPlaying ? Color(hex: "E50914") : .gray)
                                    .font(.system(size: 16, weight: .medium))
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
            .frame(maxWidth: 280, alignment: message.isUser ? .trailing : .leading)
            
            if message.isUser {
                Spacer(minLength: 50)
            } else {
                Spacer(minLength: 50)
            }
        }
        .opacity(isVisible ? 1 : 0)
        .scaleEffect(scale)
        .offset(y: isVisible ? 0 : 20)
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                isVisible = true
                scale = 1.0
            }
        }
    }
}

// Custom shape for chat bubbles with different corner radii
struct ChatBubbleShape: Shape {
    let isUser: Bool
    let cornerRadius: CGFloat
    let smallCornerRadius: CGFloat
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath()
        
        if isUser {
            // User message: rounded on left, small on right
            path.move(to: CGPoint(x: rect.minX + cornerRadius, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX - smallCornerRadius, y: rect.minY))
            path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY + smallCornerRadius), controlPoint: CGPoint(x: rect.maxX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - smallCornerRadius))
            path.addQuadCurve(to: CGPoint(x: rect.maxX - smallCornerRadius, y: rect.maxY), controlPoint: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX + cornerRadius, y: rect.maxY))
            path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY - cornerRadius), controlPoint: CGPoint(x: rect.minX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + cornerRadius))
            path.addQuadCurve(to: CGPoint(x: rect.minX + cornerRadius, y: rect.minY), controlPoint: CGPoint(x: rect.minX, y: rect.minY))
        } else {
            // Character message: small on left, rounded on right
            path.move(to: CGPoint(x: rect.minX + smallCornerRadius, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX - cornerRadius, y: rect.minY))
            path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY + cornerRadius), controlPoint: CGPoint(x: rect.maxX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - cornerRadius))
            path.addQuadCurve(to: CGPoint(x: rect.maxX - cornerRadius, y: rect.maxY), controlPoint: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX + smallCornerRadius, y: rect.maxY))
            path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY - smallCornerRadius), controlPoint: CGPoint(x: rect.minX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + smallCornerRadius))
            path.addQuadCurve(to: CGPoint(x: rect.minX + smallCornerRadius, y: rect.minY), controlPoint: CGPoint(x: rect.minX, y: rect.minY))
        }
        
        path.close()
        return Path(path.cgPath)
    }
}

