import SwiftUI

struct CineTalkView: View {
    @StateObject private var viewModel: CineTalkViewModel
    @Environment(\.presentationMode) var presentationMode
    
    init(movieId: String? = nil, movieTitle: String? = nil) {
        _viewModel = StateObject(wrappedValue: CineTalkViewModel(movieId: movieId, movieTitle: movieTitle))
    }
    
    var body: some View {
        ZStack {
            Color(hex: "141414").edgesIgnoringSafeArea(.all)
            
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
                Text("Ciné-Talk")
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
    
    var body: some View {
        VStack(spacing: 0) {
            // Enhanced Header with gradient
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [Color(hex: "1F1F1F"), Color(hex: "141414")]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                
                HStack(spacing: 16) {
                    Button(action: {
                        voiceManager.stopSpeaking()
                        voiceManager.stopRecording()
                        onBack()
                    }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.white)
                            .font(.system(size: 20, weight: .semibold))
                            .frame(width: 32, height: 32)
                            .background(Color.white.opacity(0.1))
                            .clipShape(Circle())
                    }
                    
                    // Character info with better layout
                    HStack(spacing: 12) {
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
                        .frame(width: 44, height: 44)
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .stroke(LinearGradient(
                                    gradient: Gradient(colors: [Color(hex: "E50914"), Color(hex: "FF5A5F")]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ), lineWidth: 2)
                        )
                        .shadow(color: Color(hex: "E50914").opacity(0.3), radius: 4, x: 0, y: 2)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(character.name)
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(.white)
                            
                            HStack(spacing: 4) {
                                Circle()
                                    .fill(voiceManager.isPlaying ? Color.green : Color.green)
                                    .frame(width: 8, height: 8)
                                Text(voiceManager.isPlaying ? "Speaking..." : "Active now")
                                    .font(.system(size: 12))
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    
                    Spacer()
                    
                    // Voice toggle button
                    Button(action: {
                        autoPlayVoice.toggle()
                        if !autoPlayVoice {
                            voiceManager.stopSpeaking()
                        }
                    }) {
                        Image(systemName: autoPlayVoice ? "speaker.wave.2.fill" : "speaker.slash.fill")
                            .foregroundColor(autoPlayVoice ? Color(hex: "E50914") : .gray)
                            .font(.system(size: 18))
                            .frame(width: 32, height: 32)
                            .background(Color.white.opacity(0.1))
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 12)
            }
            .frame(height: 80)
            
            // Messages with improved scrolling
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(viewModel.messages) { message in
                            MessageBubble(
                                message: message,
                                characterAvatarUrl: character.avatarUrl,
                                characterName: character.name,
                                isPlaying: voiceManager.isPlaying && !message.isUser,
                                onPlayVoice: {
                                    if !message.isUser {
                                        voiceManager.speak(message.text)
                                    }
                                }
                            )
                                .id(message.id)
                                .transition(.scale.combined(with: .opacity))
                        }
                    }
                    .padding()
                }
                .onChange(of: viewModel.messages.count) { _ in
                    if let lastId = viewModel.messages.last?.id {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            proxy.scrollTo(lastId, anchor: .bottom)
                        }
                        
                        // Auto-play voice for character responses
                        if let lastMessage = viewModel.messages.last, !lastMessage.isUser, autoPlayVoice {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                voiceManager.speak(lastMessage.text)
                            }
                        }
                    }
                }
            }
            
            // Voice recording indicator
            if voiceManager.isRecording {
                HStack(spacing: 12) {
                    Circle()
                        .fill(Color.red)
                        .frame(width: 12, height: 12)
                        .scaleEffect(voiceManager.isRecording ? 1.2 : 1.0)
                        .animation(Animation.easeInOut(duration: 0.8).repeatForever(), value: voiceManager.isRecording)
                    
                    Text(voiceManager.recognizedText.isEmpty ? "Listening..." : voiceManager.recognizedText)
                        .font(.system(size: 14))
                        .foregroundColor(.white)
                        .lineLimit(2)
                    
                    Spacer()
                }
                .padding()
                .background(Color(hex: "2B2B2B"))
                .cornerRadius(12)
                .padding(.horizontal)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            
            // Enhanced Input Area
            VStack(spacing: 0) {
                Divider()
                    .background(Color.white.opacity(0.1))
                
                HStack(spacing: 12) {
                    // Microphone button
                    Button(action: {
                        if voiceManager.isRecording {
                            voiceManager.stopRecording()
                        } else {
                            voiceManager.startRecording { text in
                                // Show transcription in text field for review/edit
                                inputText = text
                                // Focus on text field to show keyboard if user wants to edit
                                isTextFieldFocused = true
                            }
                        }
                    }) {
                        ZStack {
                            Circle()
                                .fill(
                                    voiceManager.isRecording
                                    ? LinearGradient(
                                        gradient: Gradient(colors: [Color.red, Color.red.opacity(0.7)]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                    : LinearGradient(
                                        gradient: Gradient(colors: [Color.white.opacity(0.2), Color.white.opacity(0.1)]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 48, height: 48)
                                .shadow(
                                    color: voiceManager.isRecording ? Color.red.opacity(0.5) : Color.clear,
                                    radius: 8,
                                    x: 0,
                                    y: 4
                                )
                            
                            Image(systemName: voiceManager.isRecording ? "stop.circle.fill" : "mic.fill")
                                .foregroundColor(.white)
                                .font(.system(size: 20, weight: .semibold))
                                .scaleEffect(voiceManager.isRecording ? 1.1 : 1.0)
                                .animation(.spring(response: 0.3), value: voiceManager.isRecording)
                        }
                    }
                    
                    // Text field with enhanced styling
                    HStack {
                        TextField("Message...", text: $inputText)
                            .focused($isTextFieldFocused)
                            .disabled(voiceManager.isRecording)
                            .foregroundColor(.white)
                            .accentColor(Color(hex: "E50914"))
                        
                        if !inputText.isEmpty {
                            Button(action: {
                                inputText = ""
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.gray)
                                    .font(.system(size: 16))
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color(hex: "2B2B2B"))
                    .cornerRadius(24)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(isTextFieldFocused ? Color(hex: "E50914").opacity(0.5) : Color.clear, lineWidth: 1)
                    )
                    
                    // Enhanced send button
                    Button(action: {
                        if !inputText.isEmpty {
                            viewModel.sendMessage(inputText)
                            inputText = ""
                        }
                    }) {
                        ZStack {
                            Circle()
                                .fill(
                                    inputText.isEmpty || viewModel.isLoading
                                    ? LinearGradient(
                                        gradient: Gradient(colors: [Color.gray.opacity(0.3), Color.gray.opacity(0.2)]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                    : LinearGradient(
                                        gradient: Gradient(colors: [Color(hex: "E50914"), Color(hex: "FF5A5F")]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 48, height: 48)
                                .shadow(
                                    color: inputText.isEmpty || viewModel.isLoading ? Color.clear : Color(hex: "E50914").opacity(0.4),
                                    radius: 8,
                                    x: 0,
                                    y: 4
                                )
                            
                            if viewModel.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Image(systemName: "arrow.up")
                                    .foregroundColor(.white)
                                    .font(.system(size: 18, weight: .bold))
                            }
                        }
                    }
                    .disabled(inputText.isEmpty || viewModel.isLoading)
                    .animation(.spring(response: 0.3), value: inputText.isEmpty)
                }
                .padding(.horizontal)
                .padding(.vertical, 12)
                .background(Color(hex: "1F1F1F"))
            }
        }
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color(hex: "141414"), Color.black]),
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .alert("Voice Error", isPresented: .constant(voiceManager.errorMessage != nil)) {
            Button("OK") {
                voiceManager.errorMessage = nil
            }
        } message: {
            Text(voiceManager.errorMessage ?? "")
        }
    }
}

struct MessageBubble: View {
    let message: CineTalkMessage
    let characterAvatarUrl: String
    let characterName: String
    let isPlaying: Bool
    let onPlayVoice: () -> Void
    @State private var isVisible = false
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 10) {
            if !message.isUser {
                // Character avatar with glow effect
                AsyncImage(url: URL(string: characterAvatarUrl)) { image in
                    image.resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray.opacity(0.3)
                }
                .frame(width: 36, height: 36)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(Color(hex: "E50914").opacity(0.3), lineWidth: 1)
                )
                .shadow(color: Color(hex: "E50914").opacity(0.2), radius: 4, x: 0, y: 2)
            }
            
            VStack(alignment: message.isUser ? .trailing : .leading, spacing: 4) {
                // Character name for non-user messages
                if !message.isUser {
                    Text(characterName)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.gray)
                        .padding(.leading, 4)
                }
                
                // Message bubble with enhanced styling
                HStack(spacing: 8) {
                    Text(message.text)
                        .font(.system(size: 15))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(
                            message.isUser
                            ? LinearGradient(
                                gradient: Gradient(colors: [Color(hex: "E50914"), Color(hex: "FF5A5F")]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            : LinearGradient(
                                gradient: Gradient(colors: [Color(hex: "2B2B2B"), Color(hex: "252525")]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .foregroundColor(.white)
                        .cornerRadius(20)
                        .shadow(
                            color: message.isUser ? Color(hex: "E50914").opacity(0.3) : Color.black.opacity(0.2),
                            radius: message.isUser ? 8 : 4,
                            x: 0,
                            y: 2
                        )
                    
                    // Voice play button for character messages
                    if !message.isUser {
                        Button(action: onPlayVoice) {
                            Image(systemName: isPlaying ? "speaker.wave.2.fill" : "speaker.fill")
                                .foregroundColor(isPlaying ? Color(hex: "E50914") : .gray)
                                .font(.system(size: 14))
                                .padding(8)
                                .background(Color.white.opacity(0.1))
                                .clipShape(Circle())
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
        .offset(y: isVisible ? 0 : 20)
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                isVisible = true
            }
        }
    }
}
