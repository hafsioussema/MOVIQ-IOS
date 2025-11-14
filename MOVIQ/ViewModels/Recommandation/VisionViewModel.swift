import Foundation
import Combine
import UIKit

class VisionViewModel: ObservableObject {
    @Published var suggestedMovies: [Movie] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var analysisType: String = "ambiance"
    @Published var detectedItems: [String] = []
    @Published var confidence: Double = 0.0
    @Published var selectedImage: UIImage?
    
    private let apiBaseURL = "http://localhost:3000"
    private var cancellables = Set<AnyCancellable>()
    
    let analysisTypes = ["ambiance", "actor", "movie"]
    
    // MARK: - Analyze Image
    func analyzeImage(_ image: UIImage) {
        isLoading = true
        errorMessage = nil
        selectedImage = image
        
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            errorMessage = "Impossible de compresser l'image"
            isLoading = false
            return
        }
        
        let base64Image = imageData.base64EncodedString()
        let request = ImageAnalysisRequest(
            imageBase64: base64Image,
            analysisType: analysisType
        )
        
        guard let url = URL(string: "\(apiBaseURL)/vision/analyze") else {
            errorMessage = "URL invalide"
            isLoading = false
            return
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            urlRequest.httpBody = try JSONEncoder().encode(request)
        } catch {
            errorMessage = "Erreur d'encodage"
            isLoading = false
            return
        }
        
        URLSession.shared.dataTaskPublisher(for: urlRequest)
            .map { $0.data }
            .decode(type: ImageAnalysisResponse.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = "Erreur: \(error.localizedDescription)"
                }
            } receiveValue: { [weak self] response in
                self?.suggestedMovies = response.suggestedMovies
                self?.detectedItems = response.detectedItems
                self?.confidence = response.confidence
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Search by Visual Similarity
    func searchBySimilarAmbiance(to movieId: String) {
        isLoading = true
        errorMessage = nil
        
        var urlComponents = URLComponents(string: "\(apiBaseURL)/vision/similar-ambiance")
        urlComponents?.queryItems = [
            URLQueryItem(name: "movieId", value: movieId)
        ]
        
        guard let url = urlComponents?.url else {
            errorMessage = "URL invalide"
            isLoading = false
            return
        }
        
        URLSession.shared.dataTaskPublisher(for: url)
            .map { $0.data }
            .decode(type: [Movie].self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] movies in
                self?.suggestedMovies = movies
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Get Confidence Percentage
    func getConfidencePercentage() -> String {
        return String(format: "%.0f%%", confidence * 100)
    }
    
    // MARK: - Get Confidence Label
    func getConfidenceLabel() -> String {
        if confidence > 0.8 {
            return "Très confiant"
        } else if confidence > 0.6 {
            return "Assez confiant"
        } else if confidence > 0.4 {
            return "Modérément confiant"
        } else {
            return "Faible confiance"
        }
    }
    
    // MARK: - Reset
    func reset() {
        selectedImage = nil
        suggestedMovies.removeAll()
        detectedItems.removeAll()
        confidence = 0.0
        errorMessage = nil
    }
}
