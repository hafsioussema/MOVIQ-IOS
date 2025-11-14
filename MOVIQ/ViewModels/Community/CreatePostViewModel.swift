import SwiftUI

class CreatePostViewModel: ObservableObject {
    @Published var text: String = ""
    @Published var selectedEmotion: Mood? = nil
    @Published var selectedImages: [String] = []
    @Published var selectedImageData: Data? = nil
    @Published var showImagePicker = false
    @Published var searchMovieText: String = ""
    @Published var selectedMovie: (posterURL: URL?, title: String, genre: String)? = nil
    @Published var selectedTMDBMovieId: Int? = nil
    @Published var isCreating: Bool = false
    @Published var error: String? = nil
    
    var isValid: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    @MainActor
    func createPost() async throws -> Post {
        guard isValid else {
            throw NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Content is required"])
        }
        
        isCreating = true
        error = nil
        
        do {
            let tags = extractTags(from: text)
            
            let post = try await FeedService.shared.createPost(
                content: text,
                tmdbMovieId: selectedTMDBMovieId,
                mood: selectedEmotion?.rawValue,
                tags: tags.isEmpty ? nil : tags,
                imageData: selectedImageData,
                fileName: selectedImageData != nil ? "image.jpg" : nil,
                mimeType: selectedImageData != nil ? "image/jpeg" : nil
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
    
    // legacy removed
    
    func reset() {
        text = ""
        selectedEmotion = nil
        selectedImages = []
        selectedImageData = nil
        searchMovieText = ""
        selectedMovie = nil
        selectedTMDBMovieId = nil
    }
}
