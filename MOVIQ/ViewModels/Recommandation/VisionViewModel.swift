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
    @Published var analysisHistory: [VisionAnalysisHistory] = []
    @Published var analysisResult: VisionAnalysisResult?
    @Published var colorPalette: [String] = []
    @Published var mood: String = ""
    @Published var analysisText: String = ""
    
    private let recommendationService = RecommendationService.shared
    private var cancellables = Set<AnyCancellable>()
    
    let analysisTypes = ["ambiance", "actor", "movie"]
    
    // MARK: - Analyze Image
    func analyzeImage(_ image: UIImage, analysisType: String = "ambiance") {
        print("📱 iOS ViewModel: analyzeImage called with type: \(analysisType)")
        isLoading = true
        errorMessage = nil
        selectedImage = image
        self.analysisType = analysisType
        
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            errorMessage = "Impossible de compresser l'image"
            isLoading = false
            return
        }
        
        let base64Image = imageData.base64EncodedString()
        
        Task {
            do {
                print("📱 iOS: Sending request to backend with analysisType: \(analysisType)")
                let result = try await recommendationService.analyzeImage(
                    imageData: base64Image,
                    mimeType: "image/jpeg",
                    description: nil,
                    analysisType: analysisType
                )
                print("📱 iOS: Received result - Mood: \(result.mood), Detected: \(result.detectedElements)")
                
                DispatchQueue.main.async {
                    self.analysisResult = result
                    self.suggestedMovies = result.recommendedMovies
                    self.detectedItems = result.detectedElements
                    self.confidence = Double(result.confidence) / 100.0
                    self.colorPalette = result.colorPalette
                    self.mood = result.mood
                    self.analysisText = result.analysisText
                    self.isLoading = false
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = "Erreur: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }
    
    // MARK: - Get Analysis History
    func getAnalysisHistory() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let history = try await recommendationService.getAnalysisHistory(limit: 10)
                DispatchQueue.main.async {
                    self.analysisHistory = history
                    self.isLoading = false
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = "Erreur lors du chargement de l'historique"
                    self.isLoading = false
                }
            }
        }
    }
    
    // MARK: - Delete Analysis
    func deleteAnalysis(_ analysisId: String) {
        Task {
            do {
                let success = try await recommendationService.deleteAnalysis(analysisId)
                if success {
                    DispatchQueue.main.async {
                        self.analysisHistory.removeAll { $0._id == analysisId }
                    }
                } else {
                    DispatchQueue.main.async {
                        self.errorMessage = "Impossible de supprimer l'analyse"
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = "Erreur: \(error.localizedDescription)"
                }
            }
        }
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
        analysisResult = nil
        colorPalette.removeAll()
        mood = ""
        analysisText = ""
    }
}

// MARK: - Models
struct VisionAnalysisResult: Codable {
    let genres: [String]
    let mood: String
    let confidence: Int
    let detectedElements: [String]
    let colorPalette: [String]
    let recommendedMovies: [Movie]
    let analysisText: String
    let timestamp: Date
}

struct VisionAnalysisHistory: Codable, Identifiable {
    let _id: String
    let userId: String
    let imageThumbnail: String
    let result: VisionAnalysisResult
    let timestamp: Date
    
    var id: String { _id }
}
