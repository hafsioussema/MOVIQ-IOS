import Foundation
import SwiftUI
import Combine

class SoloQuizViewModel: ObservableObject {
    
    @Published var quizFinished = false
    @Published var correctAnswers = 0
    @Published var totalTimeSpent: Int = 0

    @Published var questions: [QuizQuestion] = []
    @Published var currentIndex: Int = 0
    @Published var score: Int = 0
    @Published var timeLeft: Int = 30
    
    @Published var selectedAnswer: String? = nil
    @Published var isCorrect: Bool? = nil
    @Published var disableAnswers: Bool = false

    @Published var showQuitAlert = false
    
    private var timer: AnyCancellable?
    var difficulty: String = "easy"
    var rounds: Int = 10

    init(difficulty: String = "easy", rounds: Int = 10) {
        self.difficulty = difficulty
        self.rounds = rounds
        
        switch difficulty {
        case "easy":   timeLeft = 30
        case "medium": timeLeft = 25
        case "hard":   timeLeft = 20
        default:       timeLeft = 30
        }

        fetchFilmAndSeriesQuestions()
    }

    // MARK: - Fetch Film + Series
    func fetchFilmAndSeriesQuestions() {

        func fetchCategory(_ urlString: String, completion: @escaping ([QuizQuestion]) -> Void) {
            guard let url = URL(string: urlString) else { completion([]); return }

            URLSession.shared.dataTask(with: url) { data, _, _ in
                guard let data = data,
                      let decoded = try? JSONDecoder().decode(TriviaResponse.self, from: data) else {
                    completion([])
                    return
                }

                let mapped = decoded.results.map { item in
                    QuizQuestion(
                        question: item.question.decodedHTML,
                        answers: ([item.correct_answer] + item.incorrect_answers)
                            .map { $0.decodedHTML }
                            .shuffled(),
                        correctAnswer: item.correct_answer.decodedHTML
                    )
                }

                completion(mapped)
            }.resume()
        }

        let filmURL   = "https://opentdb.com/api.php?amount=\(rounds)&type=multiple&category=11&difficulty=\(difficulty)"
        let seriesURL = "https://opentdb.com/api.php?amount=\(rounds)&type=multiple&category=14&difficulty=\(difficulty)"

        var finalQuestions: [QuizQuestion] = []

        fetchCategory(filmURL) { filmQuestions in
            DispatchQueue.main.async {
                finalQuestions.append(contentsOf: filmQuestions)

                fetchCategory(seriesURL) { seriesQuestions in
                    DispatchQueue.main.async {
                        finalQuestions.append(contentsOf: seriesQuestions)

                        if finalQuestions.count < self.rounds {
                            self.fetchMoreQuestions(alreadyHave: finalQuestions)
                        } else {
                            self.questions = Array(finalQuestions.shuffled().prefix(self.rounds))
                            self.startTimer()
                        }
                    }
                }
            }
        }
    }
    
    
    // MARK: - SAVE SCORE TO BACKEND
    func sendScoreToBackend() {
        guard let userId = UserDefaults.standard.string(forKey: "userId") else {
            print("❌ No userId found — cannot save score")
            return
        }

        // Capitalize difficulty for backend (Easy, Medium, Hard)
        let capitalizedDifficulty = difficulty.prefix(1).uppercased() + difficulty.dropFirst()
        
        ScoreService.shared.saveScore(
            userId: userId,
            score: self.score,
            difficulty: capitalizedDifficulty,
            totalQuestions: self.questions.count,
            correctAnswers: self.correctAnswers
        ) { success in
            if success {
                print("✅ Score saved successfully!")
            } else {
                print("❌ Failed to save score")
            }
        }
    }



    func fetchMoreQuestions(alreadyHave: [QuizQuestion]) {
        var current = alreadyHave

        let fallbackURL = "https://opentdb.com/api.php?amount=5&type=multiple&category=11&difficulty=\(difficulty)"

        guard let url = URL(string: fallbackURL) else { return }

        URLSession.shared.dataTask(with: url) { data, _, _ in
            guard let data = data,
                  let decoded = try? JSONDecoder().decode(TriviaResponse.self, from: data) else {

                DispatchQueue.main.async {
                    if current.count < self.rounds {
                        self.fetchMoreQuestions(alreadyHave: current)
                    }
                }
                return
            }

            let mapped = decoded.results.map { item in
                QuizQuestion(
                    question: item.question.decodedHTML,
                    answers: ([item.correct_answer] + item.incorrect_answers)
                        .map { $0.decodedHTML }
                        .shuffled(),
                    correctAnswer: item.correct_answer.decodedHTML
                )
            }

            current.append(contentsOf: mapped)

            DispatchQueue.main.async {
                if current.count < self.rounds {
                    self.fetchMoreQuestions(alreadyHave: current)
                } else {
                    self.questions = Array(current.shuffled().prefix(self.rounds))
                    self.startTimer()
                }
            }
        }.resume()
    }

    // MARK: - Timer
    func startTimer() {
        // Redundant timer logic removed. Use View-driven timer instead.
        timer?.cancel()
    }

    func handleTimeOut() {
        disableAnswers = true
        
        selectedAnswer = nil
        isCorrect = false

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.goNext()
        }
    }

    func answerTapped(_ answer: String) {
        disableAnswers = true
        selectedAnswer = answer
        isCorrect = (answer == currentQuestion.correctAnswer)

        if isCorrect == true {
            score += 300
            correctAnswers += 1
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.goNext()
        }
    }

    func goNext() -> Bool {
        disableAnswers = false
        selectedAnswer = nil
        isCorrect = nil
        
        if currentIndex < questions.count - 1 {
            currentIndex += 1
            timeLeft = initialTimeForDifficulty()
            startTimer()
            return false // Not finished
        } else {
            timer?.cancel()
            sendScoreToBackend()
            quizFinished = true
            return true // Finished
        }
    }
    
    func submitAnswerAndGoNext() -> Bool {
        return goNext()
    }

    func initialTimeForDifficulty() -> Int {
        switch difficulty {
        case "easy": return 30
        case "medium": return 22
        case "hard": return 18
        default: return 30
        }
    }

    var currentQuestion: QuizQuestion {
        questions.isEmpty
            ? QuizQuestion(question: "", answers: [], correctAnswer: "")
            : questions[currentIndex]
    }

    // MARK: - 🔥 FINAL RETRY FUNCTION
    func restartQuiz() {
        timer?.cancel()

        print("[SoloQuizViewModel] restartQuiz() called — resetting state and fetching new questions")

        currentIndex = 0
        score = 0
        correctAnswers = 0
        totalTimeSpent = 0
        
        selectedAnswer = nil
        isCorrect = nil
        disableAnswers = false
        
        quizFinished = false
        timeLeft = initialTimeForDifficulty()

        questions = []
        fetchFilmAndSeriesQuestions()
    }
}


// MARK: - API models
struct TriviaResponse: Codable {
    let results: [TriviaItem]
}

struct TriviaItem: Codable {
    let question: String
    let correct_answer: String
    let incorrect_answers: [String]
}


// MARK: - HTML decoding
extension String {
    var decodedHTML: String {
        guard let data = self.data(using: .utf8) else { return self }
        let decoded = try? NSAttributedString(
            data: data,
            options: [
                .documentType: NSAttributedString.DocumentType.html,
                .characterEncoding: String.Encoding.utf8.rawValue
            ],
            documentAttributes: nil
        ).string
        return decoded ?? self
    }
}

extension SoloQuizViewModel {
    static var preview: SoloQuizViewModel {
        let vm = SoloQuizViewModel(difficulty: "easy")
        
        vm.questions = [
            QuizQuestion(
                question: "Which movie won the Oscar for Best Picture in 2024?",
                answers: ["Oppenheimer", "Barbie", "Poor Things", "Killers of the Flower Moon"],
                correctAnswer: "Oppenheimer"
            )
        ]
        
        vm.currentIndex = 0
        vm.score = 0
        vm.timeLeft = 20
        vm.disableAnswers = false
        vm.quizFinished = false

        return vm
    }
}
