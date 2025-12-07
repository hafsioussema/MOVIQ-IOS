import SwiftUI
import Foundation

// MARK: - Data Models
<<<<<<< HEAD

// Group Model for local multiplayer
struct PlayerGroup: Identifiable, Hashable {
    let id = UUID()
    var name: String
    var members: [String] // Individual member names
    var color: Color // Unique color for the group
    
    var playerCount: Int {
        members.count
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: PlayerGroup, rhs: PlayerGroup) -> Bool {
        lhs.id == rhs.id
    }
    
    // Predefined color palette for groups
    static let colorPalette: [Color] = [
        Color(red: 0.4, green: 0.76, blue: 0.95),  // Sky Blue
        Color(red: 1.0, green: 0.6, blue: 0.4),    // Coral
        Color(red: 0.6, green: 0.9, blue: 0.6),    // Mint Green
        Color(red: 0.95, green: 0.77, blue: 0.4),  // Gold
        Color(red: 0.85, green: 0.55, blue: 0.85), // Lavender
        Color(red: 0.4, green: 0.85, blue: 0.85),  // Turquoise
        Color(red: 1.0, green: 0.7, blue: 0.7),    // Pink
        Color(red: 0.7, green: 0.85, blue: 0.4)    // Lime
    ]
}

struct LocalAnswerResult: Identifiable {
    let id = UUID()
    let groupName: String // Changed from playerName
=======
struct LocalAnswerResult: Identifiable {
    let id = UUID()
    let playerName: String
>>>>>>> origin/main
    let roundIndex: Int
    let question: EmojiMovieQuestion
    let userAnswer: String
    let isCorrect: Bool
}

// MARK: - ViewModel
class LocalMultiplayerViewModel: ObservableObject {
    
<<<<<<< HEAD
    // MARK: - Groups
    @Published var groups: [PlayerGroup] = []
    @Published var groupError: String? = nil
    @Published var currentEditingGroup: PlayerGroup? = nil // Track which group is being edited
    
    func createGroup(name: String) -> Bool {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmed.isEmpty {
            groupError = "Group name cannot be empty"
            return false
        }
        
        if groups.count >= 4 {
            groupError = "Maximum 4 teams allowed"
            return false
        }
        
        if groups.contains(where: { $0.name.lowercased() == trimmed.lowercased() }) {
            groupError = "This group name already exists"
            return false
        }
        
        // Assign color from palette based on group count
        let color = PlayerGroup.colorPalette[groups.count % PlayerGroup.colorPalette.count]
        
        let newGroup = PlayerGroup(name: trimmed, members: [], color: color)
        currentEditingGroup = newGroup
        groupError = nil
        return true
    }
    
    func addMemberToCurrentGroup(name: String) {
        guard var group = currentEditingGroup else { return }
        
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmed.isEmpty {
            groupError = "Member name cannot be empty"
            return
        }
        
        if group.members.contains(where: { $0.lowercased() == trimmed.lowercased() }) {
            groupError = "This member already exists in the group"
            return
        }
        
        if group.members.count >= 4 {
            groupError = "Maximum 4 members per group"
            return
        }
        
        group.members.append(trimmed)
        currentEditingGroup = group
        groupError = nil
    }
    
    func finishEditingGroup() {
        guard let group = currentEditingGroup else { return }
        
        if group.members.isEmpty {
            groupError = "Group must have at least 1 member"
            return
        }
        
        groups.append(group)
        currentEditingGroup = nil
        groupError = nil
    }
    
    func cancelEditingGroup() {
        currentEditingGroup = nil
        groupError = nil
    }
    
    func removeGroup(_ group: PlayerGroup) {
        groups.removeAll { $0.id == group.id }
    }
    
    func clearGroups() {
        groups.removeAll()
        currentEditingGroup = nil
        groupError = nil
=======
    // MARK: - Players
    @Published var players: [String] = []
    @Published var playerError: String? = nil
    
    func addPlayer(name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmed.isEmpty {
            playerError = "Name cannot be empty"
            return
        }
        
        if players.contains(where: { $0.lowercased() == trimmed.lowercased() }) {
            playerError = "This name already exists"
            return
        }
        
        players.append(trimmed)
        playerError = nil
    }
    
    func removePlayer(name: String) {
        players.removeAll { $0 == name }
    }
    
    func clearPlayers() {
        players.removeAll()
        playerError = nil
>>>>>>> origin/main
    }
    
    // MARK: - Settings
    let roundsOptions = [5, 10, 15, 20]
    @Published var selectedRounds: Int = 5
    
    let difficulties = ["Easy", "Medium", "Hard"]
    @Published var selectedDifficulty: String = "Easy"
    
    let categories = ["All", "Action", "Comedy", "Animation", "Sci-Fi", "Horror"]
    @Published var selectedCategory: String = "All"
    
<<<<<<< HEAD
    // Game Mode
    let gameModes = ["Emoji Movie", "9 Guess"]
    @Published var selectedGameMode: String = "Emoji Movie"
    
    // MARK: - Game State
    @Published var questions: [EmojiMovieQuestion] = []
    @Published var nineGuessQuestions: [NineGuessQuestion] = []
=======
    // MARK: - Game State
    @Published var questions: [EmojiMovieQuestion] = []
>>>>>>> origin/main
    @Published var isLoading: Bool = false
    @Published var isSubmitting: Bool = false
    
    @Published var currentRoundIndex: Int = 0
    @Published var currentPlayerIndex: Int = 0
    @Published var userAnswer: String = ""
    @Published var showSummary: Bool = false
    
    @Published var scores: [String: Int] = [:]
    @Published var history: [LocalAnswerResult] = []
    
    // MARK: - Start Game
    func startLocalGame() {
<<<<<<< HEAD
        if groups.isEmpty || selectedRounds <= 0 {
=======
        if players.isEmpty || selectedRounds <= 0 {
>>>>>>> origin/main
            return
        }
        
        print("🔥 VM → startLocalGame()")
<<<<<<< HEAD
        print("🔧 Settings: mode=\(selectedGameMode), rounds=\(selectedRounds), diff=\(selectedDifficulty), cat=\(selectedCategory)")
        print("👥 Groups: \(groups.map { "\($0.name) (\($0.playerCount) players)" }.joined(separator: ", "))")
=======
        print("🔧 Settings: rounds=\(selectedRounds), diff=\(selectedDifficulty), cat=\(selectedCategory)")
>>>>>>> origin/main
        
        isLoading = true
        showSummary = false
        currentRoundIndex = 0
<<<<<<< HEAD
        currentPlayerIndex = 0 // Now represents current group index
        userAnswer = ""
        history = []
        scores = Dictionary(uniqueKeysWithValues: groups.map { ($0.name, 0) })
        
        Task {
            do {
                if selectedGameMode == "9 Guess" {
                    // Load 9 Guess questions
                    let url = URL(string: "http://localhost:3000/games/nine-guess/generate")!
                    var request = URLRequest(url: url)
                    request.httpMethod = "POST"
                    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
                    
                    let body: [String: Any] = [
                        "rounds": selectedRounds,
                        "difficulty": selectedDifficulty.lowercased(),
                        "category": selectedCategory.lowercased()
                    ]
                    request.httpBody = try JSONSerialization.data(withJSONObject: body)
                    
                    let (data, response) = try await URLSession.shared.data(for: request)
                    
                    guard let httpResponse = response as? HTTPURLResponse,
                          httpResponse.statusCode == 201 else {
                        throw URLError(.badServerResponse)
                    }
                    
                    let questions = try JSONDecoder().decode([NineGuessQuestion].self, from: data)
                    
                    print("🧩 9 GUESS QUESTIONS RECEIVED: \(questions.count)")
                    
                    await MainActor.run {
                        self.nineGuessQuestions = questions
                        self.questions = [] // Clear emoji questions
                        self.isLoading = false
                    }
                } else {
                    // Load Emoji Movie questions
                    let response = try await EmojiMovieAPI.shared.generateQuestions(
                        rounds: selectedRounds,
                        difficulty: selectedDifficulty,
                        category: selectedCategory
                    )
                    
                    print("🧩 EMOJI QUESTIONS RECEIVED: \(response.count)")
                    response.enumerated().forEach { i, q in
                        print("  → [\(i)] \(q.emojis) = \(q.answer)")
                    }
                    
                    await MainActor.run {
                        self.questions = response.map { dto in
                            EmojiMovieQuestion(emojis: dto.emojis, answer: dto.answer)
                        }
                        self.nineGuessQuestions = [] // Clear 9 guess questions
                        self.isLoading = false
                    }
=======
        currentPlayerIndex = 0
        userAnswer = ""
        history = []
        scores = Dictionary(uniqueKeysWithValues: players.map { ($0, 0) })
        
        Task {
            do {
                let response = try await EmojiMovieAPI.shared.generateQuestions(
                    rounds: selectedRounds,
                    difficulty: selectedDifficulty,
                    category: selectedCategory
                )
                
                print("🧩 QUESTIONS RECEIVED: \(response.count)")
                response.enumerated().forEach { i, q in
                    print("  → [\(i)] \(q.emojis) = \(q.answer)")
                }
                
                await MainActor.run {
                    self.questions = response.map { dto in
                        EmojiMovieQuestion(emojis: dto.emojis, answer: dto.answer)
                    }
                    self.isLoading = false
>>>>>>> origin/main
                }
            } catch {
                print("❌ ERROR loading questions: \(error)")
                await MainActor.run {
                    self.questions = []
<<<<<<< HEAD
                    self.nineGuessQuestions = []
=======
>>>>>>> origin/main
                    self.isLoading = false
                }
            }
        }
    }
    
    // MARK: - Submit Answer
    func submitAnswerAndNext() {
        guard currentRoundIndex < questions.count,
<<<<<<< HEAD
              currentPlayerIndex < groups.count else {
=======
              currentPlayerIndex < players.count else {
>>>>>>> origin/main
            return
        }
        
        let question = questions[currentRoundIndex]
<<<<<<< HEAD
        let currentGroup = groups[currentPlayerIndex]
        let answer = userAnswer.trimmingCharacters(in: .whitespacesAndNewlines)
        
        print("🚀 SUBMIT → group=\(currentGroup.name), answer=\(answer)")
=======
        let player = players[currentPlayerIndex]
        let answer = userAnswer.trimmingCharacters(in: .whitespacesAndNewlines)
        
        print("🚀 SUBMIT → player=\(player), answer=\(answer)")
>>>>>>> origin/main
        
        isSubmitting = true
        
        Task {
            do {
                let isCorrect: Bool
                
                if !answer.isEmpty {
                    let response = try await EmojiMovieAPI.shared.validateAnswer(
                        userAnswer: answer,
                        correctAnswer: question.answer
                    )
                    
                    print("🔎 Validation → similarity=\(response.similarity), correct=\(response.correct)")
                    
                    isCorrect = response.similarity >= 0.75 || response.correct
                } else {
                    isCorrect = false
                }
                
                await MainActor.run {
                    // Save history
                    let result = LocalAnswerResult(
<<<<<<< HEAD
                        groupName: currentGroup.name,
=======
                        playerName: player,
>>>>>>> origin/main
                        roundIndex: self.currentRoundIndex,
                        question: question,
                        userAnswer: answer,
                        isCorrect: isCorrect
                    )
                    self.history.append(result)
                    
                    // Update score
                    if isCorrect {
<<<<<<< HEAD
                        self.scores[currentGroup.name] = (self.scores[currentGroup.name] ?? 0) + 1
=======
                        self.scores[player] = (self.scores[player] ?? 0) + 1
>>>>>>> origin/main
                    }
                    
                    self.userAnswer = ""
                    self.advanceTurn()
                    self.isSubmitting = false
                }
            } catch {
                print("❌ ERROR validating answer: \(error)")
                
                await MainActor.run {
                    let result = LocalAnswerResult(
<<<<<<< HEAD
                        groupName: currentGroup.name,
=======
                        playerName: player,
>>>>>>> origin/main
                        roundIndex: self.currentRoundIndex,
                        question: question,
                        userAnswer: answer,
                        isCorrect: false
                    )
                    self.history.append(result)
                    self.userAnswer = ""
                    self.advanceTurn()
                    self.isSubmitting = false
                }
            }
        }
    }
    
    // MARK: - Turn Logic
    private func advanceTurn() {
<<<<<<< HEAD
        if currentPlayerIndex < groups.count - 1 {
=======
        if currentPlayerIndex < players.count - 1 {
>>>>>>> origin/main
            currentPlayerIndex += 1
        } else {
            if currentRoundIndex < selectedRounds - 1 {
                currentRoundIndex += 1
                currentPlayerIndex = 0
            } else {
                print("🏁 Game finished — showing summary")
                showSummary = true
            }
        }
    }
    
<<<<<<< HEAD
    // 9 Guess specific round advancement
    func advanceNineGuessRound() {
        // Rotate to next team (phone holder)
        if currentPlayerIndex < groups.count - 1 {
            currentPlayerIndex += 1
        } else {
            currentPlayerIndex = 0 // Loop back to first team
        }
        
        // Advance to next round
        if currentRoundIndex < selectedRounds - 1 {
            currentRoundIndex += 1
        } else {
            print("🏁 9 Guess game finished — showing summary")
            showSummary = true
        }
    }
    
    // MARK: - Reset Game State
    func resetGameState() {
        questions = []
        nineGuessQuestions = []
=======
    // MARK: - Reset Game State
    func resetGameState() {
        questions = []
>>>>>>> origin/main
        isLoading = false
        isSubmitting = false
        currentRoundIndex = 0
        currentPlayerIndex = 0
        userAnswer = ""
        showSummary = false
        scores = [:]
        history = []
    }
}

