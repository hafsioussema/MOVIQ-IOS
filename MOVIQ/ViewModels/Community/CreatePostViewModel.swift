import SwiftUI
import PhotosUI

class CreatePostViewModel: ObservableObject {
    @Published var text: String = ""
    @Published var selectedEmotion: Mood? = nil
    @Published var selectedTags: Set<String> = []
    @Published var selectedMedia: MediaItem? = nil
    @Published var showImagePicker = false
    @Published var searchMovieText: String = ""
    @Published var selectedMovie: (posterURL: URL?, title: String, genre: String)? = nil
    @Published var selectedTMDBMovieId: Int? = nil
    @Published var isCreating: Bool = false
    @Published var error: String? = nil
    
    // Static AI suggestions
    let aiSuggestedTags = ["thriller", "mindblown", "intense", "action", "drama", "comedy", "horror", "romance"]
    
    var isValid: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    struct MediaItem {
        let data: Data
        let type: MediaType
        let fileName: String
        let mimeType: String
        let thumbnail: UIImage?
    }
    
    func toggleTag(_ tag: String) {
        if selectedTags.contains(tag) {
            selectedTags.remove(tag)
        } else {
            selectedTags.insert(tag)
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
        
        isCreating = true
        error = nil
        
        do {
            // Extract hashtags from text
            let textTags = extractTags(from: text)
            
            // Combine with selected tags
            let allTags = Array(Set(textTags + Array(selectedTags)))
            
            let post = try await FeedService.shared.createPost(
                content: text,
                tmdbMovieId: selectedTMDBMovieId,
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
                                thumbnail: thumbnail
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
                            thumbnail: thumbnail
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
                            thumbnail: uiImage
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
    
    // legacy removed
    
    func reset() {
        text = ""
        selectedEmotion = nil
        selectedTags = []
        selectedMedia = nil
        searchMovieText = ""
        selectedMovie = nil
        selectedTMDBMovieId = nil
    }
}

import AVFoundation
