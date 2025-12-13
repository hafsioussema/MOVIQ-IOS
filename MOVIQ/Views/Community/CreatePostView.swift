import SwiftUI
import PhotosUI
import UniformTypeIdentifiers

import Foundation

struct CreatePostView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var viewModel = CreatePostViewModel()
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var showModerationAlert = false
    var onCreate: (Post) -> Void

    var body: some View {
        NavigationView {
            ZStack {
                // Background
                LinearGradient(
                    colors: [Color(hex: "#1C0B2E"), Color(hex: "#0A0514")],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Movie Search Section
                        MovieSearchSection(viewModel: viewModel)
                        
                        // Emotion Section
                        EmotionSelectorSection(selectedEmotion: $viewModel.selectedEmotion, onSelect: { mood in
                            viewModel.selectEmotion(mood)
                        })
                        
                        // Content Section
                        ContentTextSection(text: $viewModel.text, onChange: { newText in
                            viewModel.onTextChange(newText)
                        })
                        
                        // AI Suggested Tags
                        AITagsSection(viewModel: viewModel)
                        
                        // Media & GIFs Section
                        MediaGifSection(
                            selectedItem: $selectedItem,
                            selectedMedia: viewModel.selectedMedia,
                            gifSuggestions: viewModel.gifSuggestions,
                            isLoadingGifs: viewModel.isLoadingGifs,
                            onRemoveMedia: { viewModel.removeMedia() },
                            onSelectGif: { gifUrl in viewModel.selectGif(gifUrl) }
                        )
                        
                        Spacer(minLength: 80)
                    }
                    .padding()
                }
                
                // Post Button at bottom
                VStack {
                    Spacer()
                    PostButton(isEnabled: viewModel.isValid && !viewModel.isCreating) {
                        Task {
                            do {
                                let post = try await viewModel.createPost()
                                onCreate(post)
                                presentationMode.wrappedValue.dismiss()
                            } catch {
                                if viewModel.moderationError != nil {
                                    showModerationAlert = true
                                } else {
                                    print("Error creating post: \(error)")
                                }
                            }
                        }
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(.white)
                }
                
                ToolbarItem(placement: .principal) {
                    Text("Create Post")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            .onChange(of: selectedItem) { oldValue, newValue in
                Task {
                    if let item = newValue {
                        await handleMediaSelection(item: item)
                    }
                }
            }
            .alert("Inappropriate Content", isPresented: $showModerationAlert) {
                Button("OK", role: .cancel) {
                    viewModel.moderationError = nil
                }
            } message: {
                Text(viewModel.moderationError ?? "Your post contains inappropriate content and cannot be posted")
            }
        }
    }
    
    @MainActor
    private func handleMediaSelection(item: PhotosPickerItem) async {
        // 1. Check for Video
        if item.supportedContentTypes.contains(where: { $0.conforms(to: .movie) }) {
            do {
                if let movie = try await item.loadTransferable(type: MovieTransferable.self) {
                     let thumbnail = generateVideoThumbnail(url: movie.url)
                     // We need the data for upload. For now, read it from URL.
                     // Warning: Large videos might be heavy for Data. Ideally service handles URL upload.
                     let videoData = try Data(contentsOf: movie.url)
                     
                     viewModel.selectedMedia = CreatePostViewModel.MediaItem(
                         data: videoData,
                         type: .video,
                         fileName: "video_\(Int(Date().timeIntervalSince1970)).mp4",
                         mimeType: "video/mp4",
                         thumbnail: thumbnail,
                         isGif: false
                     )
                     return
                }
            } catch {
                print("Failed to load video: \(error)")
            }
        }
        
        // 2. Check for GIF (must check before generic image)
        if item.supportedContentTypes.contains(where: { $0.conforms(to: .gif) }) {
             if let data = try? await item.loadTransferable(type: Data.self) {
                 viewModel.selectedMedia = CreatePostViewModel.MediaItem(
                     data: data,
                     type: .gif,
                     fileName: "gif_\(Int(Date().timeIntervalSince1970)).gif",
                     mimeType: "image/gif",
                     thumbnail: nil,
                     isGif: false
                 )
                 return
             }
        }
        
        // 3. Fallback to Image
        if item.supportedContentTypes.contains(where: { $0.conforms(to: .image) }) {
             if let data = try? await item.loadTransferable(type: Data.self) {
                 viewModel.selectedMedia = CreatePostViewModel.MediaItem(
                     data: data,
                     type: .image,
                     fileName: "image_\(Int(Date().timeIntervalSince1970)).jpg",
                     mimeType: "image/jpeg",
                     thumbnail: nil,
                     isGif: false
                 )
             }
        }
    }
    
    private func generateVideoThumbnail(url: URL) -> UIImage? {
        let asset = AVAsset(url: url)
        let imageGenerator = AVAssetImageGenerator(asset: asset)
        imageGenerator.appliesPreferredTrackTransform = true
        
        do {
            let cgImage = try imageGenerator.copyCGImage(at: .zero, actualTime: nil)
            return UIImage(cgImage: cgImage)
        } catch {
            return nil
        }
    }
}

// Helper struct for loading video URL
struct MovieTransferable: Transferable {
    let url: URL
    
    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(contentType: .movie) { movie in
            SentTransferredFile(movie.url)
        } importing: { received in
            // Copy file to temp location
            let copy = URL.temporaryDirectory.appendingPathComponent(received.file.lastPathComponent)
            try? FileManager.default.removeItem(at: copy)
            try FileManager.default.copyItem(at: received.file, to: copy)
            return Self(url: copy)
        }
    }
}

// MARK: - Movie Search Section
struct MovieSearchSection: View {
    @ObservedObject var viewModel: CreatePostViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Search Movie")
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(.white)
            
            // Search Bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.white.opacity(0.5))
                
                TextField("Search for a movie...", text: Binding(
                    get: { viewModel.movieSearchQuery },
                    set: { viewModel.onMovieSearchQueryChange($0) }
                ))
                .foregroundColor(.white)
                .font(.system(size: 15))
                
                if !viewModel.movieSearchQuery.isEmpty {
                    Button(action: { viewModel.clearMovieSelection() }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.white.opacity(0.5))
                    }
                }
                
                if viewModel.isSearchingMovies {
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(0.8)
                }
            }
            .padding()
            .background(
                Color.white.opacity(0.1)
            )
            .cornerRadius(12)
            
            // Selected Movie Card
            if let movie = viewModel.selectedMovie {
                SelectedMovieCard(movie: movie, onClear: {
                    viewModel.clearMovieSelection()
                })
            }
            
            // Search Results Dropdown
            if viewModel.showMovieDropdown && !viewModel.movieSearchResults.isEmpty {
                VStack(spacing: 0) {
                    ForEach(viewModel.movieSearchResults.prefix(5)) { movie in
                        MovieResultItem(movie: movie) {
                            viewModel.selectMovie(movie)
                        }
                    }
                }
                .background(Color(hex: "#2A2A2A"))
                .cornerRadius(12)
                .padding(.top, 4)
            }
        }
    }
}

struct MovieResultItem: View {
    let movie: MovieSearchResult
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 12) {
                // Poster
                if let posterURLString = movie.poster, let posterURL = URL(string: posterURLString) {
                    AsyncImage(url: posterURL) { image in
                        image.resizable().aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Color.gray
                    }
                    .frame(width: 40, height: 60)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                } else {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 40, height: 60)
                        .overlay(Text("🎬").font(.system(size: 20)))
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(movie.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(2)
                    
                    if let releaseDate = movie.releaseDate {
                        Text(releaseDate)
                            .font(.system(size: 13))
                            .foregroundColor(.white.opacity(0.6))
                    }
                }
                
                Spacer()
            }
            .padding(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct SelectedMovieCard: View {
    let movie: MovieSearchResult
    let onClear: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            if let posterURLString = movie.poster, let posterURL = URL(string: posterURLString) {
                AsyncImage(url: posterURL) { image in
                    image.resizable().aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray
                }
                .frame(width: 60, height: 85)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(movie.title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(2)
                
                if let rating = movie.rating {
                    HStack(spacing: 4) {
                        Text("⭐")
                        Text(String(format: "%.1f", rating))
                            .font(.system(size: 13))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
            }
            
            Spacer()
            
            Button(action: onClear) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.white.opacity(0.5))
            }
        }
        .padding(14)
        .background(Color(hex: "#2A2A2A").opacity(0.5))
        .cornerRadius(12)
    }
}

// MARK: - Emotion Section
struct EmotionSelectorSection: View {
    @Binding var selectedEmotion: Mood?
    let onSelect: (Mood) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("How are you feeling?")
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(.white)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Mood.allCases, id: \.self) { mood in
                        EmotionChip(
                            mood: mood,
                            isSelected: selectedEmotion == mood,
                            onSelect: { onSelect(mood) }
                        )
                    }
                }
            }
        }
    }
}

struct EmotionChip: View {
    let mood: Mood
    let isSelected: Bool
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            VStack(spacing: 6) {
                Text(mood.emoji)
                    .font(.system(size: 24))
                
                Text(mood.rawValue.capitalized)
                    .font(.system(size: 13, weight: isSelected ? .bold : .medium))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                isSelected ? mood.color.opacity(0.3) : Color.white.opacity(0.1)
            )
            .cornerRadius(24)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Content Section
struct ContentTextSection: View {
    @Binding var text: String
    let onChange: (String) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("What's on your mind?")
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(.white)
            
            ZStack(alignment: .topLeading) {
                if text.isEmpty {
                    Text("Share your thoughts about a movie...")
                        .foregroundColor(.white.opacity(0.4))
                        .padding(.top, 8)
                        .padding(.leading, 5)
                }
                
                TextEditor(text: Binding(
                    get: { text },
                    set: { newValue in
                        text = newValue
                        onChange(newValue)
                    }
                ))
                .foregroundColor(.white)
                .scrollContentBackground(.hidden)
                .frame(minHeight: 120)
            }
            .padding()
            .background(Color.white.opacity(0.1))
            .cornerRadius(16)
        }
    }
}

// MARK: - AI Tags Section
struct AITagsSection: View {
    @ObservedObject var viewModel: CreatePostViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("AI Suggested Tags")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(.white)
                
                if viewModel.isGeneratingTags {
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(0.7)
                }
            }
            
            if !viewModel.aiSuggestedTags.isEmpty {
                FlowLayout(spacing: 8) {
                    ForEach(viewModel.aiSuggestedTags, id: \.self) { tag in
                        TagChip(
                            tag: tag,
                            isSelected: viewModel.selectedTags.contains(tag),
                            onToggle: { viewModel.toggleTag(tag) }
                        )
                    }
                }
            } else if viewModel.text.count >= 10 && !viewModel.isGeneratingTags {
                Text("Type more to get AI suggestions...")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.5))
            }
        }
    }
}

struct TagChip: View {
    let tag: String
    let isSelected: Bool
    let onToggle: () -> Void
    
    var body: some View {
        Button(action: onToggle) {
            Text("#\(tag)")
                .font(.system(size: 14, weight: isSelected ? .bold : .medium))
                .foregroundColor(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    isSelected
                        ? LinearGradient(
                            colors: [Color(hex: "#A259FF"), Color(hex: "#7B2CBF")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        : LinearGradient(
                            colors: [Color.white.opacity(0.1), Color.white.opacity(0.1)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                )
                .cornerRadius(20)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Media & GIF Section
struct MediaGifSection: View {
    @Binding var selectedItem: PhotosPickerItem?
    let selectedMedia: CreatePostViewModel.MediaItem?
    let gifSuggestions: [String]
    let isLoadingGifs: Bool
    let onRemoveMedia: () -> Void
    let onSelectGif: (String) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Add Media or GIF")
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(.white)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    // Upload Media Card
                    if selectedMedia == nil {
                        PhotosPicker(selection: $selectedItem, matching: .any(of: [.images, .videos])) {
                            UploadMediaCard()
                        }
                    } else {
                        SelectedMediaCard(mediaItem: selectedMedia!, onRemove: onRemoveMedia)
                    }
                    
                    // GIF Suggestions
                    if isLoadingGifs {
                        ProgressView()
                            .tint(.white)
                            .frame(width: 120, height: 120)
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(12)
                    } else {
                        ForEach(gifSuggestions.prefix(10), id: \.self) { gifUrl in
                            GifSuggestionCard(
                                gifUrl: gifUrl,
                                isSelected: selectedMedia?.isGif == true,
                                onSelect: { onSelectGif(gifUrl) }
                            )
                        }
                    }
                }
            }
        }
    }
}

struct UploadMediaCard: View {
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 32))
                .foregroundColor(Color(hex: "#A259FF"))
            
            Text("Upload")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.white)
        }
        .frame(width: 120, height: 120)
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
    }
}

struct SelectedMediaCard: View {
    let mediaItem: CreatePostViewModel.MediaItem
    let onRemove: () -> Void
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            if mediaItem.type == .gif {
                // Use animated GIF view for GIFs
                AnimatedGIFView(data: mediaItem.data)
                    .frame(width: 120, height: 120)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            } else if let uiImage = UIImage(data: mediaItem.data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 120, height: 120)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.gray)
                    .frame(width: 120, height: 120)
            }
            
            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.white)
                    .background(Circle().fill(Color.black.opacity(0.6)))
            }
            .padding(8)
        }
    }
}

struct GifSuggestionCard: View {
    let gifUrl: String
    let isSelected: Bool
    let onSelect: () -> Void
    
    var body: some View {
        Group {
            if let url = URL(string: gifUrl) {
                AnimatedGIFFromURL(url: url)
                    .frame(width: 120, height: 120)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? Color(hex: "#A259FF") : Color.clear, lineWidth: 3)
                    )
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 120, height: 120)
            }
        }
        .contentShape(Rectangle()) // Make entire frame tappable
        .onTapGesture {
            print("🎬 GIF tapped: \(gifUrl)")
            onSelect()
        }
    }
}

// MARK: - Post Button
struct PostButton: View {
    let isEnabled: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text("Post")
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    isEnabled
                        ? LinearGradient(
                            colors: [Color(hex: "#A259FF"), Color(hex: "#7B2CBF")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        : LinearGradient(
                            colors: [Color.gray, Color.gray],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                )
                .cornerRadius(16)
        }
        .disabled(!isEnabled)
        .padding(.horizontal)
        .padding(.bottom, 20)
    }
}

import AVFoundation
