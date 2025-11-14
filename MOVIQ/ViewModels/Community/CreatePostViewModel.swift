import SwiftUI

class CreatePostViewModel: ObservableObject {
    @Published var text: String = ""
    @Published var selectedEmotion: Emotion? = nil
    @Published var selectedImages: [String] = []
    @Published var showImagePicker = false
    @Published var searchMovieText: String = ""
    @Published var selectedMovie: (posterURL: URL?, title: String, genre: String)? = nil
    
    var isValid: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    func createPost() -> PostModel {
        // Convert String URLs to MediaType
        let mediaTypes: [MediaType] = selectedImages.map { urlString in
            if let url = URL(string: urlString) {
                return .image(url)
            }
            return .image(nil)
        }
        
        return PostModel(
            id: UUID().uuidString,
            author: UserModel.alice,
            timestamp: Date(),
            text: text,
            media: mediaTypes,
            movieLink: selectedMovie,
            emotion: selectedEmotion,
            likes: 0,
            comments: [],
            isWatchGroup: false,
            watchGroupInfo: nil,
            isTrending: false,
            badges: []
        )
    }
    
    func reset() {
        text = ""
        selectedEmotion = nil
        selectedImages = []
        searchMovieText = ""
        selectedMovie = nil
    }
}
