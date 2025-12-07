import Foundation
import Combine

class ChatbotViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var inputText: String = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var conversationId: String = UUID().uuidString
    @Published var suggestedMovies: [Movie] = []
    
<<<<<<< HEAD
    private let apiBaseURL = "http://localhost:3000"
=======
    private let apiBaseURL = AppConfig.baseURL
>>>>>>> origin/main
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Send Message
    func sendMessage(_ text: String) {
        guard !text.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        
        // Add user message to chat
        let userMessage = ChatMessage(
            content: text,
            isFromUser: true,
            timestamp: Date()
        )
        messages.append(userMessage)
        inputText = ""
        isLoading = true
        errorMessage = nil
        
        // Send to backend
        let request = ChatbotRequest(
            message: text,
            conversationId: conversationId
        )
        
        guard let url = URL(string: "\(apiBaseURL)/chatbot/message") else {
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
            .decode(type: ChatbotResponse.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = error.localizedDescription
                    // Add error message to chat
                    let errorMessage = ChatMessage(
                        content: "Désolé, une erreur s'est produite. Veuillez réessayer.",
                        isFromUser: false,
                        timestamp: Date()
                    )
                    self?.messages.append(errorMessage)
                }
            } receiveValue: { [weak self] response in
                // Add bot response
                let botMessage = ChatMessage(
                    content: response.reply,
                    isFromUser: false,
                    timestamp: Date(),
                    movieSuggestions: response.movieSuggestions
                )
                self?.messages.append(botMessage)
                
                // Update conversation ID
                self?.conversationId = response.conversationId
                
                // Update suggested movies if any
                if let movies = response.movieSuggestions {
                    self?.suggestedMovies = movies
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Clear Chat
    func clearChat() {
        messages.removeAll()
        conversationId = UUID().uuidString
        suggestedMovies.removeAll()
    }
    
    // MARK: - Quick Questions Suggestions
    func getQuickQuestions() -> [String] {
        return [
            "Recommande-moi un film drôle de moins d'1h30",
            "Quel est le meilleur film d'action ?",
            "Je suis triste, quoi regarder ?",
            "Films tendance en ce moment ?",
            "Acteurs que j'aime vraiment ?"
        ]
    }
    
    // MARK: - Send Quick Question
    func sendQuickQuestion(_ question: String) {
        sendMessage(question)
    }
}