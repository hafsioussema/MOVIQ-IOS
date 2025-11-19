import Foundation
import Combine
import UIKit

class VisionViewModel: ObservableObject {
    @Published var suggestedMovies: [Movie] = []
    @Published var isLoading = false
    @Published var isLoadingMovies = false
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

    // New Gemini properties
    @Published var detectedActorName: String?
    @Published var detectedSubjects: [FilmSubject] = []
    @Published var showValidationPrompt = false
    
    private let recommendationService = RecommendationService.shared
    private let geminiService = GeminiService.shared
    private var cancellables = Set<AnyCancellable>()
    
    let analysisTypes = ["ambiance", "actor", "movie"]
    
    // MARK: - Analyze Image with Gemini
    func analyzeImage(_ image: UIImage, analysisType: String = "ambiance") {
        isLoading = true
        errorMessage = nil
        selectedImage = image
        self.analysisType = analysisType
        
        Task {
            do {
                // Use Gemini for film detection if analyzing actor or movie
                if analysisType == "actor" || analysisType == "movie" {
                    let result = try await geminiService.detectFilmSubjects(imageData: image)
                    
                    DispatchQueue.main.async {
                        self.confidence = result.confidence ?? 0.0
                        self.detectedSubjects = result.subjects
                        
                        // Poster detection
                        if let posterSubject = result.subjects.first(where: { $0.type == "poster" }),
                           let metadata = posterSubject.metadata,
                           let titleValue = metadata["possible_movie_title"],
                           case .string(let movieTitle) = titleValue {
                            
                            self.detectedItems = [movieTitle]
                            self.detectedActorName = movieTitle
                            self.analysisText = "🎬 \(movieTitle)"
                            self.searchMoviesByTitle(movieTitle)
                            
                        } else {
                            // Actor / other subjects
                            self.detectedItems = result.subjects.map { subject in
                                "\(subject.label) (\(subject.type))"
                            }
                            
                            if let mainSubject = result.subjects.first {
                                self.detectedActorName = mainSubject.label
                                self.analysisText = "Detected: \(mainSubject.label) (\(mainSubject.type)) - Confidence: \(String(format: "%.0f%%", mainSubject.confidence * 100))"
                                
                                if mainSubject.type == "actor" {
                                    let actorName = mainSubject.label.replacingOccurrences(of: "acteur: ", with: "")
                                    self.searchMoviesByActor(actorName)
                                }
                            }
                        }
                        
                        self.isLoading = false
                    }
                } else {
                    // Ambiance mode — old service
                    guard let imageData = image.jpegData(compressionQuality: 0.8) else {
                        DispatchQueue.main.async {
                            self.errorMessage = "Unable to compress image"
                            self.isLoading = false
                        }
                        return
                    }
                    
                    let base64Image = imageData.base64EncodedString()
                    
                    let result = try await recommendationService.analyzeImage(
                        imageData: base64Image,
                        mimeType: "image/jpeg",
                        description: nil,
                        analysisType: analysisType
                    )
                    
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
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = "Error: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }
    
    // MARK: - Analyze Film Image (Alternative)
    func analyzeFilmImage(_ image: UIImage) {
        isLoading = true
        errorMessage = nil
        selectedImage = image
        analysisType = "actor"
        
        Task {
            do {
                let result = try await geminiService.analyzeFilmImage(imageData: image)
                
                DispatchQueue.main.async {
                    self.confidence = result.confidence
                    self.detectedItems = result.subjects.map { "\($0.label) (\($0.type))" }
                    self.detectedActorName = result.description
                    self.detectedSubjects = result.subjects
                    self.analysisText = result.description ?? "No film subjects detected"
                    self.isLoading = false
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = "Error: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }
    
    // MARK: - History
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
                    self.errorMessage = "Error loading history"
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
                        self.errorMessage = "Unable to delete analysis"
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = "Error: \(error.localizedDescription)"
                }
            }
        }
    }
    
    // MARK: - Confidence Formatting
    func getConfidencePercentage() -> String {
        return String(format: "%.0f%%", confidence * 100)
    }
    
    func getConfidenceLabel() -> String {
        if confidence > 0.8 {
            return "Very confident"
        } else if confidence > 0.6 {
            return "Fairly confident"
        } else if confidence > 0.4 {
            return "Moderately confident"
        } else {
            return "Low confidence"
        }
    }
    
    // MARK: - Validate Film Detection
    func validateFilmDetection(actorName: String) {
        Task {
            do {
                DispatchQueue.main.async {
                    self.errorMessage = nil
                    self.showValidationPrompt = false
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = "Failed to validate: \(error.localizedDescription)"
                }
            }
        }
    }
    
    // MARK: - Search Movies by Actor
    func searchMoviesByActor(_ actorName: String) {
        DispatchQueue.main.async {
            self.isLoadingMovies = true
            self.suggestedMovies = []
        }
        
        Task {
            do {
                let moviesWithActor = try await recommendationService.getMoviesByActor(actorName: actorName, limit: nil)
                
                DispatchQueue.main.async {
                    self.suggestedMovies = moviesWithActor
                    self.isLoadingMovies = false
                    if moviesWithActor.isEmpty {
                        self.errorMessage = "Aucun film trouvé avec \(actorName)"
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.isLoadingMovies = false
                    self.errorMessage = "Erreur lors de la recherche: \(error.localizedDescription)"
                }
            }
        }
    }
    
    // MARK: - Search Movies by Title
    func searchMoviesByTitle(_ movieTitle: String) {
        DispatchQueue.main.async {
            self.isLoadingMovies = true
            self.suggestedMovies = []
        }
        
        Task {
            do {
                let allMovies = try await recommendationService.getTrendingMovies(timeframe: "week", limit: 50)
                
                let searchTitleLower = movieTitle.lowercased()
                let keyWords = extractKeyWords(from: searchTitleLower)
                
                var moviesWithScores: [(movie: Movie, score: Double)] = []
                
                for movie in allMovies {
                    let score = calculateTitleSimilarity(
                        detected: searchTitleLower,
                        actual: movie.title.lowercased(),
                        keyWords: keyWords
                    )
                    if score > 0.5 {
                        moviesWithScores.append((movie, score))
                    }
                }
                
                let bestMatches = moviesWithScores.sorted { $0.score > $1.score }
                
                DispatchQueue.main.async {
                    self.isLoadingMovies = false
                    if !bestMatches.isEmpty {
                        self.suggestedMovies = [bestMatches[0].movie]
                    } else {
                        self.errorMessage = "Film '\(movieTitle)' non trouvé"
                        self.suggestedMovies = []
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.isLoadingMovies = false
                    self.errorMessage = "Erreur: \(error.localizedDescription)"
                }
            }
        }
    }
    
    // MARK: - Helpers
    private func extractKeyWords(from title: String) -> [String] {
        let cleaned = title
            .replacingOccurrences(of: "[0-9]", with: "", options: .regularExpression)
            .replacingOccurrences(of: "[^a-z ]", with: "", options: .regularExpression)
            .trimmingCharacters(in: .whitespaces)
        
        return cleaned
            .split(separator: " ")
            .map { String($0) }
            .filter { $0.count > 2 }
    }
    
    private func calculateTitleSimilarity(detected: String, actual: String, keyWords: [String]) -> Double {
        if actual.contains(detected) || detected.contains(actual) {
            return 1.0
        }
        
        var matchingWords = 0
        for keyword in keyWords {
            if actual.contains(keyword) {
                matchingWords += 1
            }
        }
        
        if keyWords.isEmpty {
            return 0.0
        }
        
        return Double(matchingWords) / Double(keyWords.count)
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
        detectedActorName = nil
        detectedSubjects.removeAll()
        showValidationPrompt = false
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
