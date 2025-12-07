import Foundation
import Combine

class RecommendationViewModel: NSObject, ObservableObject {
    @Published var recommendations: [Movie] = []
    @Published var userTasteProfile: UserTasteProfile?
    @Published var viewingStats: ViewingStatistics?
    @Published var trendingMovies: [Movie] = []
    @Published var personalizedMovies: [Movie] = []
    @Published var userProfile: UserProfile?
    @Published var isLoading = false
    @Published var isTrendingLoading = false
    @Published var isPersonalizedLoading = false
    @Published var errorMessage: String?
    @Published var selectedMood: String = "all"
    @Published var selectedDuration: Int? = nil
    
<<<<<<< HEAD
    private let apiBaseURL = "http://localhost:3000" // À adapter selon votre config
=======
    private let apiBaseURL = AppConfig.baseURL
>>>>>>> origin/main
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Get Personalized Recommendations
    func getRecommendations(mood: String?, availableTime: Int?, genres: [String]? = nil) {
        isLoading = true
        errorMessage = nil
        
        let request = RecommendationRequest(
            mood: mood,
            availableTime: availableTime,
            excludeGenres: nil,
            includeGenres: genres
        )
        
        guard let url = URL(string: "\(apiBaseURL)/recommendations") else {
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
            errorMessage = "Erreur d'encodage: \(error.localizedDescription)"
            isLoading = false
            return
        }
        
        URLSession.shared.dataTaskPublisher(for: urlRequest)
            .map { $0.data }
            .decode(type: RecommendationResponse.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] response in
                self?.recommendations = response.movies
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Get Quick Suggestion (One instant recommendation)
    func getQuickSuggestion(mood: String? = nil, availableTime: Int? = nil) {
        isLoading = true
        errorMessage = nil
        
        var urlComponents = URLComponents(string: "\(apiBaseURL)/recommendations/quick")
        var queryItems: [URLQueryItem] = []
        
        if let mood = mood {
            queryItems.append(URLQueryItem(name: "mood", value: mood))
        }
        if let time = availableTime {
            queryItems.append(URLQueryItem(name: "availableTime", value: String(time)))
        }
        
        urlComponents?.queryItems = queryItems
        
        guard let url = urlComponents?.url else {
            errorMessage = "URL invalide"
            isLoading = false
            return
        }
        
        URLSession.shared.dataTaskPublisher(for: url)
            .map { $0.data }
            .decode(type: QuickSuggestion.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] suggestion in
                self?.recommendations = [suggestion.movie]
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Get User Taste Profile
    func getUserTasteProfile() {
        isLoading = true
        errorMessage = nil
        
        guard let url = URL(string: "\(apiBaseURL)/api/recommendations/users/me/taste-profile") else {
            errorMessage = "URL invalide"
            isLoading = false
            return
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "GET"
        urlRequest.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Add authorization token if available
        if let token = AuthService.shared.getToken() {
            urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        URLSession.shared.dataTaskPublisher(for: urlRequest)
            .map { $0.data }
            .decode(type: UserTasteProfile.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] profile in
                self?.userTasteProfile = profile
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Get Viewing Statistics
    func getViewingStatistics() {
        isLoading = true
        errorMessage = nil
        
        guard let url = URL(string: "\(apiBaseURL)/api/recommendations/users/me/statistics") else {
            errorMessage = "URL invalide"
            isLoading = false
            return
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "GET"
        urlRequest.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Add authorization token if available
        if let token = AuthService.shared.getToken() {
            urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        URLSession.shared.dataTaskPublisher(for: urlRequest)
            .map { $0.data }
            .decode(type: ViewingStatistics.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = error.localizedDescription
                    print("❌ Error fetching viewing stats: \(error.localizedDescription)")
                }
            } receiveValue: { [weak self] stats in
                self?.viewingStats = stats
                print("✅ Loaded viewing statistics")
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Add Movie Review
    func addMovieReview(movieId: String, rating: Double, emotion: String, review: String) {
        isLoading = true
        errorMessage = nil
        
        let reviewData: [String: Any] = [
            "movieId": movieId,
            "rating": rating,
            "emotion": emotion,
            "review": review,
            "watchedAt": ISO8601DateFormatter().string(from: Date())
        ]
        
        guard let url = URL(string: "\(apiBaseURL)/reviews") else {
            errorMessage = "URL invalide"
            isLoading = false
            return
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            urlRequest.httpBody = try JSONSerialization.data(withJSONObject: reviewData)
        } catch {
            errorMessage = "Erreur d'encodage"
            isLoading = false
            return
        }
        
        URLSession.shared.dataTaskPublisher(for: urlRequest)
            .map { $0.data }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = error.localizedDescription
                } else {
                    // Rafraîchir les stats et profil après ajout de review
                    self?.getViewingStatistics()
                    self?.getUserTasteProfile()
                }
            } receiveValue: { _ in }
            .store(in: &cancellables)
    }
    
    // MARK: - Get User Profile
    func getUserProfile() {
        isLoading = true
        errorMessage = nil
        
        guard let url = URL(string: "\(apiBaseURL)/user/me") else {
            errorMessage = "URL invalide"
            isLoading = false
            return
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "GET"
        urlRequest.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Add authorization token if available
        if let token = AuthService.shared.getToken() {
            urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        URLSession.shared.dataTaskPublisher(for: urlRequest)
            .map { $0.data }
            .decode(type: UserProfile.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = error.localizedDescription
                    print("❌ Error fetching user profile: \(error.localizedDescription)")
                }
<<<<<<< HEAD
            } receiveValue: { [weak self] profile in
                self?.userProfile = profile
                print("✅ Loaded user profile: \(profile.username)")
                // Load personalized recommendations
                self?.getPersonalizedRecommendations()
=======
            }             receiveValue: { [weak self] profile in
                self?.userProfile = profile
                print("✅ Loaded user profile: \(profile.username)")
                // Load personalized recommendations
                self?.getPersonalizedRecommendations(limit: 20)
>>>>>>> origin/main
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Get Personalized Recommendations
<<<<<<< HEAD
    func getPersonalizedRecommendations() {
=======
    func getPersonalizedRecommendations(limit: Int = 20) {
>>>>>>> origin/main
        isPersonalizedLoading = true
        errorMessage = nil
        
        var urlComponents = URLComponents(string: "\(apiBaseURL)/api/recommendations/personalized/advanced")
        var queryItems: [URLQueryItem] = [
<<<<<<< HEAD
            URLQueryItem(name: "limit", value: "5")
=======
            URLQueryItem(name: "limit", value: String(limit))
>>>>>>> origin/main
        ]
        
        urlComponents?.queryItems = queryItems
        
        guard let url = urlComponents?.url else {
            errorMessage = "URL invalide"
            isPersonalizedLoading = false
            return
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "GET"
        urlRequest.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Add authorization token if available
        if let token = AuthService.shared.getToken() {
            urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        URLSession.shared.dataTaskPublisher(for: urlRequest)
            .map { $0.data }
            .decode(type: [Movie].self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isPersonalizedLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = error.localizedDescription
                    print("❌ Error fetching advanced personalized movies: \(error.localizedDescription)")
                }
            } receiveValue: { [weak self] movies in
                self?.personalizedMovies = movies
                print("✅ Loaded \(movies.count) advanced personalized movies")
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Get Trending Movies
    func getTrendingMovies(timeframe: String = "week", limit: Int = 5) {
        isTrendingLoading = true
        errorMessage = nil
        
        var urlComponents = URLComponents(string: "\(apiBaseURL)/api/recommendations/movies/trending")
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "timeframe", value: timeframe),
            URLQueryItem(name: "limit", value: String(limit))
        ]
        
        urlComponents?.queryItems = queryItems
        
        guard let url = urlComponents?.url else {
            errorMessage = "URL invalide"
            isTrendingLoading = false
            return
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "GET"
        urlRequest.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Add authorization token if available
        if let token = AuthService.shared.getToken() {
            urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        URLSession.shared.dataTaskPublisher(for: urlRequest)
            .map { $0.data }
            .decode(type: [Movie].self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isTrendingLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = error.localizedDescription
                    print("❌ Error fetching trending movies: \(error.localizedDescription)")
                }
            } receiveValue: { [weak self] movies in
                self?.trendingMovies = movies
                print("✅ Loaded \(movies.count) trending movies")
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Analyze Image for Visual Search
    func analyzeImage(imageData: Data, analysisType: String = "ambiance") {
        isLoading = true
        errorMessage = nil
        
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
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] response in
                self?.recommendations = response.suggestedMovies
            }
            .store(in: &cancellables)
    }
}
