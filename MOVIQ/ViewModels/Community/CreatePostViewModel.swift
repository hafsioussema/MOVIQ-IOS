import SwiftUI
import PhotosUI

class CreatePostViewModel: ObservableObject {
    @Published var text: String = ""
    @Published var selectedEmotion: Mood? = nil
    @Published var selectedTags: Set<String> = []
    @Published var selectedMedia: MediaItem? = nil
    @Published var showImagePicker = false
    
    // Movie search
    @Published var movieSearchQuery: String = ""
    @Published var movieSearchResults: [MovieSearchResult] = []
    @Published var selectedMovie: MovieSearchResult? = nil
    @Published var isSearchingMovies: Bool = false
    @Published var showMovieDropdown: Bool = false
    
    // AI Tags
    @Published var aiSuggestedTags: [String] = []
    @Published var isGeneratingTags: Bool = false
    
    // GIFs
    @Published var gifSuggestions: [String] = []
    @Published var isLoadingGifs: Bool = false
    
    @Published var isCreating: Bool = false
    @Published var error: String? = nil
    @Published var moderationError: String? = nil
    
    private var movieSearchTask: Task<Void, Never>?
    private var tagGenerationTask: Task<Void, Never>?
    
    var isValid: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    struct MediaItem {
        let data: Data
        let type: MediaType
        let fileName: String
        let mimeType: String
        let thumbnail: UIImage?
        let isGif: Bool
    }
    
    // Movie search with debounce
    func onMovieSearchQueryChange(_ query: String) {
        movieSearchQuery = query
        movieSearchTask?.cancel()
        
        guard query.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2 else {
            movieSearchResults = []
            showMovieDropdown = false
            return
        }
        
        movieSearchTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 second debounce
            guard !Task.isCancelled else { return }
            await searchMovies(query: query)
        }
    }
    
    @MainActor
    private func searchMovies(query: String) async {
        isSearchingMovies = true
        do {
            movieSearchResults = try await PostIntelligenceService.shared.searchMovies(query: query)
            showMovieDropdown = !movieSearchResults.isEmpty
        } catch {
            print("Error searching movies: \(error)")
        }
        isSearchingMovies = false
    }
    
    func selectMovie(_ movie: MovieSearchResult) {
        selectedMovie = movie
        movieSearchQuery = movie.title
        showMovieDropdown = false
        movieSearchResults = []
    }
    
    func clearMovieSelection() {
        selectedMovie = nil
        movieSearchQuery = ""
        showMovieDropdown = false
    }
    
    // Text change with tag generation
    func onTextChange(_ newText: String) {
        text = newText
        tagGenerationTask?.cancel()
        
        guard newText.trimmingCharacters(in: .whitespacesAndNewlines).count >= 10 else {
            aiSuggestedTags = []
            return
        }
        
        tagGenerationTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_000_000_000) // 1 second debounce
            guard !Task.isCancelled else { return }
            await generateTags(textContent: newText)
        }
    }
    
    @MainActor
    private func generateTags(textContent: String) async {
        isGeneratingTags = true
        do {
            aiSuggestedTags = try await PostIntelligenceService.shared.generateSmartTags(text: textContent)
        } catch {
            print("Error generating tags: \(error)")
            aiSuggestedTags = ["movie", "cinema", "film", "entertainment"]
        }
        isGeneratingTags = false
    }
    
    func toggleTag(_ tag: String) {
        if selectedTags.contains(tag) {
            selectedTags.remove(tag)
        } else {
            selectedTags.insert(tag)
        }
        
        // Refresh GIF suggestions when tags change
        Task {
            await loadGifSuggestions()
        }
    }
    
    func selectEmotion(_ mood: Mood) {
        selectedEmotion = mood
        
        // Refresh GIF suggestions when emotion changes
        Task {
            await loadGifSuggestions()
        }
    }
    
    // Load GIF suggestions based on mood and tags
    @MainActor
    private func loadGifSuggestions() {
        Task {
            isLoadingGifs = true
            do {
                let mood = selectedEmotion?.rawValue
                let tags = Array(selectedTags)
                
                if mood != nil || !tags.isEmpty {
                    gifSuggestions = try await PostIntelligenceService.shared.getGifSuggestions(
                        mood: mood,
                        tags: tags
                    )
                } else {
                    gifSuggestions = []
                }
            } catch {
                print("Error loading GIFs: \(error)")
                gifSuggestions = []
            }
            isLoadingGifs = false
        }
    }
    
    func selectGif(_ gifUrl: String) {
        print("📥 Selecting GIF: \(gifUrl)")
        Task {
            do {
                // Download GIF data
                guard let url = URL(string: gifUrl) else {
                    print("❌ Invalid GIF URL: \(gifUrl)")
                    return
                }
                print("⬇️ Downloading GIF from: \(url)")
                let (data, _) = try await URLSession.shared.data(from: url)
                print("✅ Downloaded \(data.count) bytes")
                
                await MainActor.run {
                    selectedMedia = MediaItem(
                        data: data,
                        type: .gif,
                        fileName: "gif_\(Int(Date().timeIntervalSince1970)).gif",
                        mimeType: "image/gif",
                        thumbnail: nil,
                        isGif: true
                    )
                    print("✅ GIF selected and set as media")
                }
            } catch {
                print("❌ Error downloading GIF: \(error)")
            }
        }
    }
    
    func removeMedia() {
        selectedMedia = nil
    }
    
    @MainActor
    func createPost() async throws -> Post {
        guard isValid else {
            throw NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Content is required"])
        }
        
        // Check content moderation
        let isSafe = try await ModerationService.shared.checkContent(text)
        if !isSafe {
            moderationError = "Your post contains inappropriate content and cannot be posted"
            throw NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: moderationError!])
        }
        
        isCreating = true
        error = nil
        moderationError = nil
        
        do {
            // Extract hashtags from text
            let textTags = extractTags(from: text)
            
            // Combine with selected tags
            let allTags = Array(Set(textTags + Array(selectedTags)))
            
            let post = try await FeedService.shared.createPost(
                content: text,
                tmdbMovieId: selectedMovie?.id,
                mood: selectedEmotion?.rawValue,
                tags: allTags.isEmpty ? nil : allTags,
                imageData: selectedMedia?.data,
                fileName: selectedMedia?.fileName,
                mimeType: selectedMedia?.mimeType
            )
            
            reset()
            isCreating = false
            return post
        } catch {
            isCreating = false
            self.error = error.localizedDescription
            throw error
        }
    }
    
    private func extractTags(from text: String) -> [String] {
        let words = text.components(separatedBy: .whitespacesAndNewlines)
        return words.filter { $0.hasPrefix("#") }.map { String($0.dropFirst()) }
    }
    
    @MainActor
    func handleSelectedPhoto(_ result: Result<PHPickerResult, Error>) {
        switch result {
        case .success(let pickerResult):
            let itemProvider = pickerResult.itemProvider
            
            // Check for video first
            if itemProvider.hasItemConformingToTypeIdentifier(UTType.movie.identifier) {
                itemProvider.loadFileRepresentation(forTypeIdentifier: UTType.movie.identifier) { url, error in
                    guard let url = url, error == nil else { return }
                    
                    do {
                        let data = try Data(contentsOf: url)
                        let fileName = "video_\(UUID().uuidString).mp4"
                        let thumbnail = self.generateVideoThumbnail(url: url)
                        
                        DispatchQueue.main.async {
                            self.selectedMedia = MediaItem(
                                data: data,
                                type: .video,
                                fileName: fileName,
                                mimeType: "video/mp4",
                                thumbnail: thumbnail,
                                isGif: false
                            )
                        }
                    } catch {
                        print("Error loading video: \(error)")
                    }
                }
            }
            // Check for GIF
            else if itemProvider.hasItemConformingToTypeIdentifier(UTType.gif.identifier) {
                itemProvider.loadDataRepresentation(forTypeIdentifier: UTType.gif.identifier) { data, error in
                    guard let data = data, error == nil else { return }
                    
                    let fileName = "gif_\(UUID().uuidString).gif"
                    let thumbnail = UIImage(data: data)
                    
                    DispatchQueue.main.async {
                        self.selectedMedia = MediaItem(
                            data: data,
                            type: .gif,
                            fileName: fileName,
                            mimeType: "image/gif",
                            thumbnail: thumbnail,
                            isGif: true
                        )
                    }
                }
            }
            // Check for image
            else if itemProvider.canLoadObject(ofClass: UIImage.self) {
                itemProvider.loadObject(ofClass: UIImage.self) { image, error in
                    guard let uiImage = image as? UIImage, error == nil else { return }
                    guard let data = uiImage.jpegData(compressionQuality: 0.8) else { return }
                    
                    let fileName = "image_\(UUID().uuidString).jpg"
                    
                    DispatchQueue.main.async {
                        self.selectedMedia = MediaItem(
                            data: data,
                            type: .image,
                            fileName: fileName,
                            mimeType: "image/jpeg",
                            thumbnail: uiImage,
                            isGif: false
                        )
                    }
                }
            }
            
        case .failure(let error):
            print("Photo picker error: \(error)")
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
    
    func reset() {
        text = ""
        selectedEmotion = nil
        selectedTags = []
        selectedMedia = nil
        movieSearchQuery = ""
        movieSearchResults = []
        selectedMovie = nil
        showMovieDropdown = false
        aiSuggestedTags = []
        gifSuggestions = []
    }
}

import AVFoundation
