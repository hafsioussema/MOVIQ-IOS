import SwiftUI


// result saver
struct EmojiMovieAnswerResult: Identifiable {
    let id = UUID()
    let question: EmojiMovieQuestion
    let userAnswer: String
    let isCorrect: Bool
}

class EmojiMovieGameViewModel: ObservableObject {
    
    // MARK: Published Game State
    @Published var questions: [EmojiMovieQuestion] = []
    @Published var currentIndex: Int = 0
    @Published var userAnswer: String = ""
    @Published var score: Int = 0
    @Published var showConfetti: Bool = false
    @Published var showSummary: Bool = false
    @Published var isAnswerSubmitted: Bool = false
    @Published var lastAnswerCorrect: Bool? = nil
    @Published var isLoading: Bool = true
    @Published var results: [EmojiMovieAnswerResult] = []

    
    let totalRounds: Int
    
    // MARK: Init
    init(totalRounds: Int) {
        self.totalRounds = totalRounds
        loadQuestions()
    }
    
    // MARK: Load Questions (Local for now, API later)
    func loadQuestions() {
        isLoading = true
        
        // TODO: Replace this with API / OpenAI / Gemini later
        
        let sampleQuestions: [EmojiMovieQuestion] = [
            EmojiMovieQuestion(emojis: "🦁👑", answer: "The Lion King"),
            EmojiMovieQuestion(emojis: "🚢💔🌊", answer: "Titanic"),
            EmojiMovieQuestion(emojis: "🧙‍♂️💍", answer: "The Lord of the Rings"),
            EmojiMovieQuestion(emojis: "🕷️🧑‍⚕️", answer: "Spider-Man"),
            EmojiMovieQuestion(emojis: "👽🚲🌕", answer: "E.T."),
            EmojiMovieQuestion(emojis: "🧛‍♂️🩸", answer: "Dracula"),
            EmojiMovieQuestion(emojis: "🤖🚀", answer: "Wall-E"),
            EmojiMovieQuestion(emojis: "👦🐉", answer: "How to Train Your Dragon")
        ]
        
        // Randomly choose number of rounds
        self.questions = Array(sampleQuestions.shuffled().prefix(totalRounds))
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            self.isLoading = false
        }
    }
  
    
    

    
    // MARK: Submit Answer
    func submitAnswer() {
        guard !userAnswer.isEmpty else { return }
        guard !isAnswerSubmitted else { return }
        
        let normalizedUser = normalize(userAnswer)
        let normalizedAnswer = normalize(questions[currentIndex].answer)
        
        let isCorrect = (normalizedUser == normalizedAnswer)
        
        if isCorrect {
            score += 1
            lastAnswerCorrect = true
            triggerConfetti()
        } else {
            lastAnswerCorrect = false
        }
        
        // Save result for summary
        let result = EmojiMovieAnswerResult(
            question: questions[currentIndex],
            userAnswer: userAnswer,
            isCorrect: isCorrect
        )
        results.append(result)
        
        isAnswerSubmitted = true
    }

    // Normalize strings for comparison
    func normalize(_ text: String) -> String {
        text.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    // MARK: Confetti
    func triggerConfetti() {
        withAnimation {
            showConfetti = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) {
            withAnimation {
                self.showConfetti = false
            }
        }
    }
    
    // MARK: Next Round
    func nextRound() {
        if currentIndex + 1 >= totalRounds {
            showSummary = true
            saveScore()
        } else {
            currentIndex += 1
            userAnswer = ""
            isAnswerSubmitted = false
            lastAnswerCorrect = nil
        }
    }
    
    // MARK: Restart
    func restartGame() {
        currentIndex = 0
        userAnswer = ""
        score = 0
        isAnswerSubmitted = false
        lastAnswerCorrect = nil
        showSummary = false
        results.removeAll()       
        loadQuestions()
    }

    
    // MARK: Save Score (DB later)
    func saveScore() {
        // TODO: Save score to DB
        print("Saving score \(score)/\(totalRounds)")
    }
}
