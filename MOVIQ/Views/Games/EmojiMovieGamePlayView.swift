import SwiftUI

struct EmojiMovieGamePlayView: View {
    
    @Environment(\.dismiss) private var dismiss
    @StateObject var viewModel: EmojiMovieGameViewModel
    
    @State private var showQuitAlert = false
    @State private var showRewardDialog = false
    
    var body: some View {
        ZStack {
            background
            
            if viewModel.isLoading {
                VStack(spacing: 20) {
                    LottieView(filename: "The panda eats popcorn")
                        .frame(width: 300, height: 300)
                    Text("Loading questions...")
                        .foregroundColor(.white)
                        .font(.system(size: 16))
                }
            } else if viewModel.showSummary {
                summaryScreen
            } else if !viewModel.questions.isEmpty {
                gameplayScreen
            } else {
                // Error / Empty State
                VStack(spacing: 20) {
                    Image(systemName: "wifi.slash")
                        .font(.system(size: 50))
                        .foregroundColor(.white.opacity(0.6))
                    Text("Connection Failed")
                        .font(.title2.bold())
                        .foregroundColor(.white)
                    Text("Could not load questions.\nPlease check your internet.")
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    Button("Retry") {
                        viewModel.loadQuestions()
                    }
                    .padding(.horizontal, 30)
                    .padding(.vertical, 12)
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(12)
                    .foregroundColor(.white)
                    
                    Button("Go Back") {
                        dismiss()
                    }
                    .foregroundColor(.white.opacity(0.6))
                }
            }
            
            // Reward Dialog
            if let result = viewModel.gamificationResult, showRewardDialog {
                GamificationRewardDialog(result: result) {
                    showRewardDialog = false
                }
            }
        }
        .alert("Quit Game?", isPresented: $showQuitAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Quit", role: .destructive) { dismiss() }
        }
        .onChange(of: viewModel.gamificationResult) { result in
            if let result = result {
                if result.levelUp || !result.achievementsUnlocked.isEmpty || result.droppedCard != nil {
                    showRewardDialog = true
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden)
    }
}

// MARK: - Helpers
extension EmojiMovieGamePlayView {
    
    private var accuracyPercentage: Double {
        guard viewModel.totalRounds > 0 else { return 0 }
        let correctCount = viewModel.results.filter { $0.isCorrect }.count
        return (Double(correctCount) / Double(viewModel.totalRounds)) * 100
    }

    private var feedbackText: String {
        switch accuracyPercentage {
        case 90...:
            return "🔥 Movie genius! Incredible score."
        case 70..<90:
            return "🎬 Great job! You really know your movies."
        case 40..<70:
            return "⭐ Not bad! Keep practicing."
        default:
            return "💪 Don’t give up! Try again."
        }
    }
}

// MARK: - UI Sections
extension EmojiMovieGamePlayView {
    
    // Background
    private var background: some View {
        LinearGradient(
            colors: [
                Color(red: 0, green: 0, blue: 0), // 0xFF000000
                Color(red: 36/255, green: 0, blue: 39/255), // 0xFF240027
                Color(red: 58/255, green: 0, blue: 103/255) // 0xFF3A0067
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
    
    // MARK: Gameplay Screen
    var gameplayScreen: some View {
        VStack(spacing: 24) {
            
            header
            
            // Timer
            if viewModel.timeRemaining > 0 {
                VStack(spacing: 6) {
                    HStack {
                        Text("Time: \(viewModel.timeRemaining)s")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(viewModel.timeRemaining <= 5 ? Color(red: 229/255, green: 57/255, blue: 53/255) : .white) // 0xFFE53935
                        
                        Spacer()
                        
                        Text("⏱️")
                            .font(.system(size: 16))
                    }
                    
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.white.opacity(0.2))
                                .frame(height: 6)
                            
                            Capsule()
                                .fill(viewModel.timeRemaining <= 5 ? Color(red: 229/255, green: 57/255, blue: 53/255) : Color(red: 209/255, green: 120/255, blue: 255/255)) // 0xFFD178FF
                                .frame(width: geo.size.width * (CGFloat(viewModel.timeRemaining) / 30.0), height: 6)
                                .animation(.linear(duration: 1.0), value: viewModel.timeRemaining)
                        }
                    }
                    .frame(height: 6)
                }
                .padding(.horizontal, 24)
            }
            
            Spacer()
            
            Text(viewModel.questions[viewModel.currentIndex].emojis)
                .font(.system(size: 60)) // Closer to Android's 50sp start
                .minimumScaleFactor(0.5)
                .lineLimit(2)
                .padding()
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color.white.opacity(0.1))
                )
                .padding(.horizontal, 24)
            
            TextField("Type your guess...", text: $viewModel.userAnswer)
                .padding()
                .foregroundColor(.white)
                .background(Color.white.opacity(0.15))
                .cornerRadius(14)
                .padding(.horizontal, 24)
                .disabled(viewModel.isAnswerSubmitted || viewModel.isCheckingAnswer)
            
            // Show feedback when answer is submitted
            if viewModel.isAnswerSubmitted {
                feedbackSection
            }
            
            // Show loading indicator when checking answer
            if viewModel.isCheckingAnswer {
                HStack(spacing: 8) {
                    LottieView(filename: "The panda eats popcorn")
                        .frame(width: 40, height: 40)
                    Text("Checking answer...")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.7))
                }
                .padding(.top, 8)
            }
            
            // Combined Submit/Next button
            Button(action: {
                if viewModel.isAnswerSubmitted {
                    viewModel.nextRound()
                } else {
                    viewModel.submitAnswer()
                }
            }) {
                HStack {
                    if viewModel.isCheckingAnswer {
                        LottieView(filename: "The panda eats popcorn")
                            .frame(width: 300, height: 300)
                            .scaleEffect(0.8)
                    } else {
                        Text(viewModel.isAnswerSubmitted 
                             ? (viewModel.currentIndex + 1 == viewModel.totalRounds ? "See Results" : "Next")
                             : "Submit")
                            .fontWeight(.semibold)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    (viewModel.userAnswer.isEmpty && !viewModel.isAnswerSubmitted) || viewModel.isCheckingAnswer
                    ? Color.gray.opacity(0.3)
                    : Color(red: 209/255, green: 120/255, blue: 255/255)
                )
                .foregroundColor(.white)
                .cornerRadius(14)
            }
            .disabled((viewModel.userAnswer.isEmpty && !viewModel.isAnswerSubmitted) || viewModel.isCheckingAnswer)
            .padding(.horizontal, 24)
            
            Spacer()
        }
        .overlay(confettiOverlay)
    }
    
    private var header: some View {
        HStack {
            Button { showQuitAlert = true } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
            }
            Spacer()
            Text("Round \(viewModel.currentIndex + 1)/\(viewModel.totalRounds)")
                .foregroundColor(.white)
            Spacer()
            Text("Score: \(viewModel.score)")
                .foregroundColor(.white)
        }
        .padding(.horizontal, 24)
        .padding(.top, 14)
    }
    
    private var feedbackSection: some View {
        VStack(spacing: 10) {
            if viewModel.lastAnswerCorrect == true {
                Text("✅ Correct!")
                    .foregroundColor(Color(red: 76/255, green: 175/255, blue: 80/255)) // 0xFF4CAF50
                    .font(.title2.bold())
            } else {
                Text("❌ Wrong!")
                    .foregroundColor(Color(red: 229/255, green: 57/255, blue: 53/255)) // 0xFFE53935
                    .font(.title2.bold())
            }
        }
        .padding(.top, 10)
        .padding(.horizontal, 24)
    }
    
    
    private var confettiOverlay: some View {
        Group {
            if viewModel.showConfetti {
                ConfettiView(filename: "Confetti")
                    .frame(width: 300, height: 300)
                    .transition(.opacity)
            }
        }
    }
    
    // MARK: Summary Screen
    var summaryScreen: some View {
        VStack(spacing: 24) {
            
            VStack(spacing: 10) {
                Text("Quiz Summary")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                
                Text(feedbackText)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
            }
            .padding(.top, 40)
            
            scoreCard
            resultsList
            Spacer()
            summaryButtons
            
        }
        .overlay(confettiSummaryOverlay, alignment: .top)
    }
    
    private var scoreCard: some View {
        VStack(spacing: 12) {
            Text("\(viewModel.score)")
                .font(.system(size: 34, weight: .bold))
                .foregroundColor(.white)
            
            Text("Accuracy: \(Int(accuracyPercentage))%")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white.opacity(0.8))
            
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(0.15))
                    .frame(height: 8)
                
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 228/255, green: 132/255, blue: 255/255), // 0xFFE484FF
                                Color(red: 155/255, green: 92/255, blue: 255/255)   // 0xFF9B5CFF
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(
                        width: max(4, CGFloat(accuracyPercentage / 100) * 220),
                        height: 8
                    )
            }
            .frame(width: 220)
            
            if let result = viewModel.gamificationResult {
                SimpleXpDisplay(xp: result.xpGained)
                    .padding(.top, 8)
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.white.opacity(0.18), lineWidth: 1)
                )
        )
        .padding(.horizontal, 24)
    }
    
    private var resultsList: some View {
        VStack(alignment: .leading, spacing: 12) {
            
            Text("Your answers")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white.opacity(0.9))
            
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(viewModel.results) { result in
                        ResultRow(result: result)
                    }
                }
                .padding(.vertical, 4)
            }
            .frame(maxHeight: 250)
            
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.black.opacity(0.35))
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
        )
        .padding(.horizontal, 24)
    }
    
    private var summaryButtons: some View {
        VStack(spacing: 12) {
            Button {
                viewModel.restartGame()
            } label: {
                Text("Play Again")
                    .font(.system(size: 17, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        LinearGradient(
                            colors: [
                                Color(red: 0.90, green: 0.50, blue: 1.0),
                                Color(red: 0.60, green: 0.25, blue: 1.0)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .foregroundColor(.white)
                    .cornerRadius(18)
            }
            
            
            Button {
                dismiss()
            } label: {
                Text("Back")
                    .font(.system(size: 17, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(Color.white.opacity(0.6), lineWidth: 1)
                    )
                    .foregroundColor(.white)
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 32)
    }
    
    private var confettiSummaryOverlay: some View {
        ConfettiView(filename: "confetti on transparent background")
            .frame(width: 300, height: 300)
            .allowsHitTesting(false)
    }
}

// MARK: - Extracted Row (Fixes compiler crash)
private struct ResultRow: View {
    let result: EmojiMovieAnswerResult
    
    var body: some View {
        HStack(spacing: 12) {
            
            Text(result.question.emojis)
                .font(.system(size: 26))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(result.question.answer)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                
                if result.isCorrect {
                    Text("Correct")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.green.opacity(0.8))
                } else {
                    Text("Your answer: \(result.userAnswer)")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.7))
                }
            }
            
            Spacer()
            
            Image(systemName: result.isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.system(size: 20))
                .foregroundColor(result.isCorrect ? .green : .red)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white.opacity(0.05))
        )
    }
}
