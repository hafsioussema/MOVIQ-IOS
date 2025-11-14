import SwiftUI

struct CreatePostView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var viewModel = CreatePostViewModel()
    var onCreate: (Post) -> Void

    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "#1C0B2E"), Color(hex: "#0A0514")],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .edgesIgnoringSafeArea(.all)
                
                ScrollView {
                    VStack(spacing: 24) {
                        UserInfoSection()
                        
                        TextEditorSection(text: $viewModel.text)
                        
                        AISuggestionsSection()
                        
                        AddMediaSection(
                            showImagePicker: $viewModel.showImagePicker,
                            selectedImages: viewModel.selectedImages
                        )
                        
                        EmotionSelectorSection(selectedEmotion: $viewModel.selectedEmotion)
                        
                        MovieTagSection(searchText: $viewModel.searchMovieText)
                        
                        Spacer(minLength: 100)
                    }
                }
                
                if viewModel.isCreating {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                    ProgressView()
                        .scaleEffect(1.5)
                        .tint(.white)
                }
                
                PostButton(
                    isEnabled: viewModel.isValid && !viewModel.isCreating,
                    action: {
                        Task {
                            do {
                                let newPost = try await viewModel.createPost()
                                onCreate(newPost)
                                presentationMode.wrappedValue.dismiss()
                            } catch {
                                print("Error creating post: \(error)")
                            }
                        }
                    }
                )
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { presentationMode.wrappedValue.dismiss() }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(.white)
                    }
                }
                
                ToolbarItem(placement: .principal) {
                    Text("Create Post")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {}) {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(.white)
                            .rotationEffect(.degrees(90))
                    }
                }
            }
        }
    }
}

// MARK: - Subviews
struct UserInfoSection: View {
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "#A259FF"), Color.purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 50, height: 50)
                .overlay(
                    Text("A")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                )
            
            Text("Alex Doe")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
            
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
    }
}

struct TextEditorSection: View {
    @Binding var text: String
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: "#3D2355").opacity(0.6))
                .frame(height: 200)
            
            if text.isEmpty {
                Text("What are you thinking about, Alex?")
                    .foregroundColor(.white.opacity(0.4))
                    .font(.system(size: 16))
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
            }
            
            TextEditor(text: $text)
                .frame(height: 200)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.clear)
                .foregroundColor(.white)
                .font(.system(size: 16))
                .scrollContentBackground(.hidden)
        }
        .padding(.horizontal, 20)
    }
}

struct AISuggestionsSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("AI Suggestions")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white.opacity(0.7))
                .padding(.horizontal, 20)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    TagButton(text: "#thriller")
                    TagButton(text: "#mindblown")
                    TagButton(text: "🤯 Intense")
                }
                .padding(.horizontal, 20)
            }
        }
    }
}

struct AddMediaSection: View {
    @Binding var showImagePicker: Bool
    let selectedImages: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Add to your post")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white.opacity(0.7))
                .padding(.horizontal, 20)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    // Add Photo/Video button
                    Button(action: { showImagePicker.toggle() }) {
                        VStack(spacing: 12) {
                            Image(systemName: "photo.on.rectangle")
                                .font(.system(size: 32))
                                .foregroundColor(.white)
                            
                            Text("Add Photo/\nVideo")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                        }
                        .frame(width: 140, height: 180)
                        .background(Color(hex: "#3D2355").opacity(0.6))
                        .cornerRadius(16)
                    }
                    
                    // Mock images
                    ForEach(0..<2, id: \.self) { index in
                        ZStack(alignment: .topTrailing) {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(
                                    LinearGradient(
                                        colors: [Color(hex: "#2D6A6A"), Color(hex: "#4A5F3A")],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 140, height: 180)
                            
                            // Remove button
                            Button(action: {}) {
                                Image(systemName: "xmark")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(width: 24, height: 24)
                                    .background(Color.black.opacity(0.6))
                                    .clipShape(Circle())
                            }
                            .padding(8)
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }
}

struct EmotionSelectorSection: View {
    @Binding var selectedEmotion: Mood?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("How are you feeling?")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white.opacity(0.7))
                .padding(.horizontal, 20)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    EmotionButton(emoji: "😊", label: "Happy", isSelected: selectedEmotion == .happy, action: { selectedEmotion = .happy })
                    EmotionButton(emoji: "😢", label: "Sad", isSelected: selectedEmotion == .sad, action: { selectedEmotion = .sad })
                    EmotionButton(emoji: "�", label: "Neutral", isSelected: selectedEmotion == .neutral, action: { selectedEmotion = .neutral })
                    EmotionButton(emoji: "😱", label: "Thriller", isSelected: selectedEmotion == .thriller, action: { selectedEmotion = .thriller })
                    EmotionButton(emoji: "🤩", label: "Excited", isSelected: selectedEmotion == .excited, action: { selectedEmotion = .excited })
                    EmotionButton(emoji: "😠", label: "Angry", isSelected: selectedEmotion == .angry, action: { selectedEmotion = .angry })
                }
                .padding(.horizontal, 20)
            }
        }
    }
}

struct MovieTagSection: View {
    @Binding var searchText: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Tag a movie")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white.opacity(0.7))
                .padding(.horizontal, 20)
            
            HStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.5))
                
                TextField("", text: $searchText)
                    .placeholder(when: searchText.isEmpty) {
                        Text("Search for a movie...")
                            .foregroundColor(.white.opacity(0.4))
                            .font(.system(size: 15))
                    }
                    .foregroundColor(.white)
                    .font(.system(size: 15))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background(Color(hex: "#3D2355").opacity(0.6))
            .cornerRadius(25)
            .padding(.horizontal, 20)
        }
    }
}

struct PostButton: View {
    let isEnabled: Bool
    let action: () -> Void
    
    var body: some View {
        VStack {
            Spacer()
            
            Button(action: action) {
                Text("Post")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        LinearGradient(
                            colors: isEnabled ?
                                [Color(hex: "#A259FF"), Color(hex: "#7B2CBF")] :
                                [Color.gray.opacity(0.3), Color.gray.opacity(0.3)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(30)
            }
            .disabled(!isEnabled)
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
    }
}
