import Foundation
import Combine
import UIKit

class VisionViewModel: ObservableObject {
    @Published var suggestedMovies: [Movie] = []
    @Published var isLoading = false
<<<<<<< HEAD
    @Published var errorMessage: String?
    @Published var analysisType: String = "ambiance"
=======
    @Published var isLoadingMovies = false
    @Published var errorMessage: String?
    @Published var infoMessage: String? // Messages informatifs (non-erreurs)
    @Published var analysisType: String = "actor"
>>>>>>> origin/main
    @Published var detectedItems: [String] = []
    @Published var confidence: Double = 0.0
    @Published var selectedImage: UIImage?
    @Published var analysisHistory: [VisionAnalysisHistory] = []
    @Published var analysisResult: VisionAnalysisResult?
    @Published var colorPalette: [String] = []
    @Published var mood: String = ""
    @Published var analysisText: String = ""
<<<<<<< HEAD
    
    private let recommendationService = RecommendationService.shared
    private var cancellables = Set<AnyCancellable>()
    
    let analysisTypes = ["ambiance", "actor", "movie"]
    
    // MARK: - Analyze Image
    func analyzeImage(_ image: UIImage, analysisType: String = "ambiance") {
        isLoading = true
        errorMessage = nil
        selectedImage = image
        self.analysisType = analysisType
        
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            errorMessage = "Unable to compress image"
            isLoading = false
            return
        }
        
        let base64Image = imageData.base64EncodedString()
        
        Task {
            do {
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
=======

    // New Gemini properties
    @Published var detectedActorName: String?
    @Published var detectedSubjects: [FilmSubject] = []
    @Published var showValidationPrompt = false
    @Published var faceBounds: FaceBounds? = nil
    
    private let recommendationService = RecommendationService.shared
    private let geminiService = GeminiService.shared
    private var cancellables = Set<AnyCancellable>()
    
    let analysisTypes = ["actor", "movie"]
    
    // MARK: - Analyze Image with Gemini
    func analyzeImage(_ image: UIImage, analysisType: String = "actor") {
        isLoading = true
        errorMessage = nil
        infoMessage = nil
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
                        
                        // Extract face bounds ONLY for "actor" analysis type
                        // For "movie", we detect a poster, not a face
                        if analysisType == "actor" {
                            // Look for an "actor" subject with bounding_box
                            if let actorSubject = result.subjects.first(where: { $0.type == "actor" && $0.bounding_box != nil }) {
                                self.faceBounds = actorSubject.faceBounds
                                print("✅ Face bounds detected: \(String(describing: self.faceBounds))")
                            } else {
                                self.faceBounds = nil
                                print("⚠️ No actor with bounding box found. Subjects: \(result.subjects.count)")
                            }
                        } else {
                            // For "movie", no face bounds
                            self.faceBounds = nil
                        }
                        
                        // Poster detection
                        if let posterSubject = result.subjects.first(where: { $0.type == "poster" }),
                           let metadata = posterSubject.metadata,
                           let titleAnyCodable = metadata["possible_movie_title"],
                           case .string(let movieTitle) = titleAnyCodable {
                            
                            // Si l'utilisateur a sélectionné "actor" mais qu'un poster est détecté
                            if analysisType == "actor" {
                                self.infoMessage = "ℹ️ Un poster de film a été détecté. Essayez le mode 'Movie' pour de meilleurs résultats."
                            }
                            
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
                                
                                // Si l'utilisateur a sélectionné "movie" mais qu'un acteur est détecté
                                if analysisType == "movie" && mainSubject.type == "actor" {
                                    self.infoMessage = "ℹ️ Un acteur a été détecté au lieu d'un poster de film. Essayez le mode 'Actor' pour voir tous ses films."
                                    // Ne pas chercher les films de l'acteur en mode "Movie"
                                    self.suggestedMovies = []
                                } else if mainSubject.type == "actor" {
                                    // Mode "actor" ou autre - chercher les films normalement
                                    let actorName = mainSubject.label.replacingOccurrences(of: "acteur: ", with: "")
                                    self.searchMoviesByActor(actorName)
                                } else if mainSubject.type == "character" {
                                    // Personnage détecté mais pas d'acteur
                                    if analysisType == "actor" {
                                        self.infoMessage = "ℹ️ Un personnage a été détecté, mais pas l'acteur. Essayez une photo de l'acteur directement pour voir ses films."
                                    } else {
                                        self.infoMessage = "ℹ️ Un personnage a été détecté. Pour voir les films, essayez une photo de l'acteur ou un poster de film."
                                    }
                                } else {
                                    // Autre type détecté (non-cinématographique)
                                    if analysisType == "actor" {
                                        self.infoMessage = "ℹ️ Aucun acteur de cinéma détecté. Assurez-vous que l'image contient une photo d'acteur connu."
                                    } else if analysisType == "movie" {
                                        self.infoMessage = "ℹ️ Aucun poster de film détecté. Assurez-vous que l'image contient un poster de film ou essayez le mode 'Actor' pour une photo d'acteur."
                                    } else {
                                        self.infoMessage = "ℹ️ Aucun élément cinématographique détecté. Assurez-vous que l'image contient un acteur, un poster de film ou un personnage."
                                    }
                                }
                            } else {
                                // Aucun sujet détecté
                                if analysisType == "actor" {
                                    self.infoMessage = "ℹ️ Aucun acteur détecté dans l'image. Veuillez essayer avec une photo claire d'un acteur de cinéma."
                                } else if analysisType == "movie" {
                                    self.infoMessage = "ℹ️ Aucun poster de film détecté. Veuillez essayer avec une image de poster de film ou le mode 'Actor' pour une photo d'acteur."
                                } else {
                                    self.infoMessage = "ℹ️ Aucun élément cinématographique détecté. Veuillez essayer avec une photo d'acteur ou un poster de film."
                                }
                            }
                        }
                        
                        self.isLoading = false
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    // Check if it's a timeout error
                    let errorDescription = error.localizedDescription.lowercased()
                    let nsError = error as NSError
                    let isTimeout = errorDescription.contains("timeout") ||
                                   errorDescription.contains("timed out") ||
                                   errorDescription.contains("request timed out") ||
                                   nsError.code == NSURLErrorTimedOut
                    
                    if isTimeout {
                        self.infoMessage = "⏱️ Le traitement de l'image prend trop de temps. Veuillez essayer avec une image plus claire et de meilleure qualité."
                        self.errorMessage = nil
                    } else {
                        self.errorMessage = "Erreur: \(error.localizedDescription)"
                        self.infoMessage = nil
                    }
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
>>>>>>> origin/main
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
    
<<<<<<< HEAD
    // MARK: - Get Analysis History
=======
    // MARK: - History
>>>>>>> origin/main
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
    
<<<<<<< HEAD
    // MARK: - Get Confidence Percentage
=======
    // MARK: - Confidence Formatting
>>>>>>> origin/main
    func getConfidencePercentage() -> String {
        return String(format: "%.0f%%", confidence * 100)
    }
    
<<<<<<< HEAD
    // MARK: - Get Confidence Label
=======
>>>>>>> origin/main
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
    
<<<<<<< HEAD
=======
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
            self.infoMessage = nil // Clear previous info messages
        }
        
        Task {
            do {
                let moviesWithActor = try await recommendationService.getMoviesByActor(actorName: actorName, limit: nil)
                
                DispatchQueue.main.async {
                    self.suggestedMovies = moviesWithActor
                    self.isLoadingMovies = false
                    if moviesWithActor.isEmpty {
                        // Personne détectée mais pas dans le domaine du cinéma
                        self.infoMessage = "ℹ️ \(actorName) a été détecté(e), mais aucun film n'a été trouvé dans notre base de données. Cette personne n'est peut-être pas une actrice/acteur de cinéma, ou les informations ne sont pas disponibles."
                        self.errorMessage = nil // Utiliser infoMessage au lieu d'errorMessage
                    } else {
                        // Succès - effacer les messages d'info précédents
                        self.infoMessage = nil
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.isLoadingMovies = false
                    
                    // Check if it's a timeout error
                    let errorDescription = error.localizedDescription.lowercased()
                    let isTimeout = errorDescription.contains("timeout") ||
                                   errorDescription.contains("timed out") ||
                                   errorDescription.contains("request timed out") ||
                                   (error as NSError).code == NSURLErrorTimedOut
                    
                    if isTimeout {
                        self.infoMessage = "⏱️ La recherche des films prend trop de temps. Veuillez réessayer avec une image plus claire de l'acteur."
                        self.errorMessage = nil
                    } else {
                        self.errorMessage = "Erreur lors de la recherche: \(error.localizedDescription)"
                        self.infoMessage = nil
                    }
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
                    
                    // Check if it's a timeout error
                    let errorDescription = error.localizedDescription.lowercased()
                    let nsError = error as NSError
                    let isTimeout = errorDescription.contains("timeout") ||
                                   errorDescription.contains("timed out") ||
                                   errorDescription.contains("request timed out") ||
                                   nsError.code == NSURLErrorTimedOut
                    
                    if isTimeout {
                        self.infoMessage = "⏱️ La recherche du film prend trop de temps. Veuillez réessayer avec une image de poster plus claire."
                        self.errorMessage = nil
                    } else {
                        self.errorMessage = "Erreur: \(error.localizedDescription)"
                        self.infoMessage = nil
                    }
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
    
>>>>>>> origin/main
    // MARK: - Reset
    func reset() {
        selectedImage = nil
        suggestedMovies.removeAll()
        detectedItems.removeAll()
        confidence = 0.0
        errorMessage = nil
<<<<<<< HEAD
=======
        infoMessage = nil
>>>>>>> origin/main
        analysisResult = nil
        colorPalette.removeAll()
        mood = ""
        analysisText = ""
<<<<<<< HEAD
=======
        detectedActorName = nil
        detectedSubjects.removeAll()
        showValidationPrompt = false
        faceBounds = nil
    }
    
    // MARK: - Set Analysis Type
    func setAnalysisType(_ type: String) {
        // Si le type change, supprimer l'image et réinitialiser les résultats
        guard analysisType != type else { return }
        
        print("VisionViewModel: setAnalysisType called - current: \(analysisType), new: \(type)")
        
        // Supprimer l'image sélectionnée AVANT de changer le type
        selectedImage = nil
        
        // Réinitialiser tous les résultats
        suggestedMovies.removeAll()
        detectedItems.removeAll()
        detectedActorName = nil
        analysisText = ""
        errorMessage = nil
        infoMessage = nil
        confidence = 0.0
        detectedSubjects.removeAll()
        analysisResult = nil
        faceBounds = nil
        isLoading = false
        isLoadingMovies = false
        
        // Changer le type APRÈS avoir réinitialisé
        analysisType = type
        
        print("VisionViewModel: Analysis type changed to: \(type)")
>>>>>>> origin/main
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
