import Foundation
import SwiftUI

struct CineTalkCharacter: Identifiable, Codable {
    let id: String
    let name: String
    let movie: String?
    let avatarUrl: String
    let greeting: String
    let role: String?      // "Actor" or "Director"
    let character: String? // Character name (for actors)
    let movieTitle: String? // For context
    let gender: Int?       // 0 = not specified, 1 = female, 2 = male (TMDB format)
}

struct CineTalkMessage: Identifiable, Codable {
    var id: String = UUID().uuidString
    let text: String
    let isUser: Bool
    let timestamp: Int64 = Int64(Date().timeIntervalSince1970 * 1000)
}

struct ChatRequest: Codable {
    let characterId: String
    let message: String
    let history: [ChatHistoryItem]
}

struct ChatHistoryItem: Codable {
    let role: String
    let content: String
}

struct ChatResponse: Codable {
    let response: String
}

class CineTalkViewModel: ObservableObject {
    @Published var characters: [CineTalkCharacter] = []
    @Published var messages: [CineTalkMessage] = []
    @Published var selectedCharacter: CineTalkCharacter? = nil
    @Published var isLoading: Bool = false
    
    var movieId: String? = nil
    var movieTitle: String? = nil
    
    private let baseUrl = "http://localhost:3000/api/cine-talk" // Simulator localhost
    
    init(movieId: String? = nil, movieTitle: String? = nil) {
        self.movieId = movieId
        self.movieTitle = movieTitle
        
        if let movieId = movieId {
            fetchCharactersFromMovie(movieId: movieId)
        } else {
            fetchCharacters()
        }
    }
    
    func fetchCharacters() {
        guard let url = URL(string: "\(baseUrl)/characters") else { return }
        
        isLoading = true
        
        var request = URLRequest(url: url)
        if let token = UserDefaults.standard.string(forKey: "authToken") {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let data = data {
                    do {
                        let characters = try JSONDecoder().decode([CineTalkCharacter].self, from: data)
                        print("✅ Decoded \(characters.count) characters")
                        for char in characters {
                            print("   - \(char.name): gender=\(char.gender?.description ?? "nil")")
                        }
                        self?.characters = characters
                    } catch {
                        print("❌ Error decoding characters: \(error)")
                        if let jsonString = String(data: data, encoding: .utf8) {
                            print("   JSON: \(jsonString.prefix(500))")
                        }
                    }
                }
            }
        }.resume()
    }
    
    func fetchCharactersFromMovie(movieId: String) {
        guard let url = URL(string: "\(baseUrl)/characters/movie/\(movieId)") else { return }
        
        isLoading = true
        
        var request = URLRequest(url: url)
        if let token = UserDefaults.standard.string(forKey: "authToken") {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let data = data {
                    do {
                        let characters = try JSONDecoder().decode([CineTalkCharacter].self, from: data)
                        print("✅ Decoded \(characters.count) characters from movie")
                        for char in characters {
                            print("   - \(char.name): gender=\(char.gender?.description ?? "nil")")
                        }
                        self?.characters = characters
                    } catch {
                        print("❌ Error decoding characters: \(error)")
                        if let jsonString = String(data: data, encoding: .utf8) {
                            print("   JSON: \(jsonString.prefix(500))")
                        }
                    }
                }
            }
        }.resume()
    }
    
    func selectCharacter(_ character: CineTalkCharacter) {
        selectedCharacter = character
        messages = [
            CineTalkMessage(text: character.greeting, isUser: false)
        ]
    }
    
    func clearSelection() {
        selectedCharacter = nil
        messages = []
    }
    
    func sendMessage(_ text: String) {
        guard let character = selectedCharacter, !text.isEmpty else { return }
        
        let userMessage = CineTalkMessage(text: text, isUser: true)
        messages.append(userMessage)
        
        isLoading = true
        
        guard let url = URL(string: "\(baseUrl)/chat") else { return }
        
        let history = messages.dropLast().map { msg in
            ChatHistoryItem(role: msg.isUser ? "user" : "model", content: msg.text)
        }
        
        let chatRequest = ChatRequest(characterId: character.id, message: text, history: history)
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token = UserDefaults.standard.string(forKey: "authToken") {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        do {
            request.httpBody = try JSONEncoder().encode(chatRequest)
        } catch {
            print("Error encoding request: \(error)")
            isLoading = false
            return
        }
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let data = data {
                    do {
                        let chatResponse = try JSONDecoder().decode(ChatResponse.self, from: data)
                        let botMessage = CineTalkMessage(text: chatResponse.response, isUser: false)
                        self?.messages.append(botMessage)
                    } catch {
                        print("Error decoding response: \(error)")
                        let errorMessage = CineTalkMessage(text: "Error: Could not reach \(character.name).", isUser: false)
                        self?.messages.append(errorMessage)
                    }
                }
            }
        }.resume()
    }
}
