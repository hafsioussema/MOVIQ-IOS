import SwiftUI
import Combine

struct EmojiMovieGamePlayView: View {
    
    @Environment(\.dismiss) private var dismiss
    @StateObject var viewModel: EmojiMovieGameViewModel
    
    @State private var showQuitDialog = false
    @State private var showRedFlash = false
    
    var body: some View {
        ZStack {
            // 1. Background
            LinearGradient(
                colors: [
                    Color(red: 0, green: 0, blue: 0),
                    Color(red: 36/255, green: 0, blue: 39/255),
                    Color(red: 58/255, green: 0, blue: 103/255)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // 2. Main Content
            if viewModel.isLoading {
                loadingView
            } else if viewModel.showSummary {
                EmojiGameSummaryView(
                    viewModel: viewModel,
                    onPlayAgain: { viewModel.restartGame() },
                    onBack: { dismiss() }
                )
            } else {
                gameplayContent
            }
            
            // 3. Overlays
            if viewModel.showConfetti {
                ConfettiOverlay()
            }
            
            if showRedFlash {
                RedFlashOverlay()
            }
            
            if showQuitDialog {
                quitDialog
            }
        }
        .navigationBarHidden(true)
        .onChange(of: viewModel.isAnswerSubmitted) { submitted in
            if submitted {
                handleAutoAdvance()
            }
        }
    }
    
    // MARK: - Gameplay Content
    private var gameplayContent: some View {
        VStack {
            // Header (Exit + Rounds/Score)
            ZStack(alignment: .top) {
                // Exit Button (Top Left)
                HStack {
                    Button(action: { showQuitDialog = true }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                    }
                    Spacer()
                }
                .padding(.top, 16)
                .padding(.horizontal, 24)
                
                // Chips (Centered below)
                HStack(spacing: 20) {
                    HeaderChip(
                        text: "Round \(viewModel.currentIndex + 1)/\(viewModel.totalRounds)",
                        icon: "🎯",
                        backgroundColor: Color.white.opacity(0.08)
                    )
                    
                    HeaderChip(
                        text: "Score: \(viewModel.score)",
                        icon: "⭐",
                        backgroundColor: Color(red: 1, green: 215/255, blue: 0).opacity(0.15) // Gold
                    )
                }
                .padding(.top, 50) // Clears the top area
            }
            
            Spacer(minLength: 40)
            
            // Timer
            if viewModel.timeRemaining > 0 {
                VStack(spacing: 6) {
                    Text("Time Left: \(viewModel.timeRemaining)s")
                        .foregroundColor(viewModel.timeRemaining <= 5 ? Color(red: 229/255, green: 57/255, blue: 53/255) : .white.opacity(0.9))
                        .font(.system(size: 14, weight: .bold))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    BELevelTimerBar(
                        progress: Double(viewModel.timeRemaining) / 30.0,
                        color: viewModel.timeRemaining <= 5 ? Color(red: 229/255, green: 57/255, blue: 53/255) : Color(red: 209/255, green: 120/255, blue: 255/255)
                    )
                }
                .padding(.horizontal, 24)
            }
            
            Spacer()
            
            // Emoji Card
            if !viewModel.questions.isEmpty {
                EmojiCard(emojis: viewModel.questions[viewModel.currentIndex].emojis)
                    .padding(.horizontal, 24)
            }
            
            Spacer()
            
            // Text Field
            TextField("What's the movie?", text: $viewModel.userAnswer)
                .font(.system(size: 19, weight: .medium))
                .foregroundColor(.white)
                .padding()
                .background(Color.white.opacity(0.05))
                .cornerRadius(18)
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(Color.white.opacity(0.25), lineWidth: 1)
                )
                .padding(.horizontal, 24)
                .disabled(viewModel.isAnswerSubmitted)
                .submitLabel(.done)
                .onSubmit {
                    if !viewModel.userAnswer.isEmpty && !viewModel.isAnswerSubmitted {
                        viewModel.submitAnswer()
                    }
                }
            
            Spacer()
            
            // Submit Button
            Button(action: {
                if !viewModel.isAnswerSubmitted {
                    viewModel.submitAnswer()
                }
            }) {
                ZStack {
                    RoundedRectangle(cornerRadius: 18)
                        .fill(
                             (viewModel.userAnswer.isEmpty && !viewModel.isAnswerSubmitted) || viewModel.isCheckingAnswer
                                ? AnyShapeStyle(Color.white.opacity(0.1))
                                : AnyShapeStyle(
                                    LinearGradient(
                                        colors: [Color(red: 209/255, green: 120/255, blue: 255/255), Color(red: 139/255, green: 76/255, blue: 255/255)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                        )
                    
                    Text(buttonText)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                }
                .frame(height: 56)
                .padding(.horizontal, 24)
            }
            .disabled((viewModel.userAnswer.isEmpty && !viewModel.isAnswerSubmitted) || viewModel.isCheckingAnswer)
            
            Spacer(minLength: 40)
        }
    }
    
    private var buttonText: String {
        if viewModel.isCheckingAnswer { return "Checking..." }
        if viewModel.isAnswerSubmitted {
            return viewModel.lastAnswerCorrect == true ? "Correct!" : "Incorrect"
        }
        return "Check Answer"
    }
    
    // MARK: - Logic
    
    private func handleAutoAdvance() {
        let isCorrect = viewModel.lastAnswerCorrect == true
        
        if !isCorrect {
            // Flash red
            withAnimation { showRedFlash = true }
             let generator = UINotificationFeedbackGenerator()
             generator.notificationOccurred(.error)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                withAnimation { showRedFlash = false }
                viewModel.nextRound()
            }
        } else {
            // Success handled by VM confetti usually, just wait
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                viewModel.nextRound()
            }
        }
    }
    
    // MARK: - SubViews
    
    private var loadingView: some View {
        VStack {
            LottieView(filename: "The panda eats popcorn")
                .frame(width: 300, height: 300)
            Text("Loading questions...")
                .foregroundColor(.white.opacity(0.8))
                .font(.system(size: 18, weight: .medium))
        }
    }
    
    private var quitDialog: some View {
        ZStack {
            Color.black.opacity(0.7).ignoresSafeArea()
                .onTapGesture { /* consume tap */ }
            
            VStack(spacing: 20) {
                Text("Quit Game?")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Are you sure you want to exit? Your progress for this game will be lost.")
                    .font(.system(size: 15))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                
                Spacer().frame(height: 10)
                
                Button(action: {
                    showQuitDialog = false
                    dismiss()
                }) {
                    Text("Quit Game")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(Color(red: 229/255, green: 57/255, blue: 53/255))
                        .cornerRadius(14)
                }
                
                Button(action: { showQuitDialog = false }) {
                    Text("Stay & Play")
                        .foregroundColor(.white.opacity(0.6))
                }
            }
            .padding(24)
            .background(Color(red: 31/255, green: 0, blue: 53/255))
            .cornerRadius(24)
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(Color(red: 184/255, green: 107/255, blue: 255/255).opacity(0.4), lineWidth: 1.5)
            )
            .padding(.horizontal, 40)
        }
    }
}

// MARK: - Reusable Components

struct HeaderChip: View {
    let text: String
    let icon: String
    let backgroundColor: Color
    
    var body: some View {
        HStack(spacing: 8) {
            Text(icon)
                .font(.system(size: 16))
                .foregroundColor(.white)
            Text(text)
                .foregroundColor(.white)
                .font(.system(size: 16, weight: .bold))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(backgroundColor)
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(0.15), lineWidth: 1.2)
        )
    }
}

struct BELevelTimerBar: View {
    let progress: Double
    let color: Color
    
    var body: some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(red: 15/255, green: 0, blue: 26/255))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white.opacity(0.15), lineWidth: 1.5)
                )
            
            // Progress
            GeometryReader { geo in
                let width = geo.size.width * CGFloat(max(0.01, min(1.0, progress)))
                ZStack(alignment: .top) {
                    LinearGradient(
                        colors: [color.opacity(0.7), color, color.opacity(0.85)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    
                    // Bevel highlight
                    Rectangle()
                        .fill(Color.white.opacity(0.25))
                        .frame(height: 5)
                }
                .cornerRadius(9)
                .frame(width: width)
                .padding(3)
            }
        }
        .frame(height: 24)
    }
}

struct EmojiCard: View {
    let emojis: String
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.white.opacity(0.12), Color.white.opacity(0.05)],
                startPoint: .top,
                endPoint: .bottom
            )
            
            Text(emojis)
                .font(.system(size: 50))
                .minimumScaleFactor(0.4)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .frame(minHeight: 160, maxHeight: 220)
        .cornerRadius(24)
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
    }
}

struct ConfettiOverlay: View {
    var body: some View {
        LottieView(filename: "Confetti")
            .ignoresSafeArea()
            .allowsHitTesting(false)
    }
}

struct RedFlashOverlay: View {
    var body: some View {
        ZStack {
            Color.clear
            RadialGradient(
                gradient: Gradient(colors: [Color.clear, Color.red.opacity(0.05), Color.red.opacity(0.25)]),
                center: .center,
                startRadius: 0,
                endRadius: 500
            )
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

// MARK: - Summary View
struct EmojiGameSummaryView: View {
    let viewModel: EmojiMovieGameViewModel
    let onPlayAgain: () -> Unit
    let onBack: () -> Unit
    
    @State private var showReward = true
    
    var body: some View {
        VStack {
            Spacer().frame(height: 60)
            
            Text("Quiz Results")
                .font(.system(size: 32, weight: .heavy))
                .foregroundColor(.white)
            
            Text(accuracyText)
                .font(.system(size: 17))
                .foregroundColor(.white.opacity(0.7))
            
            Spacer().frame(height: 40)
            
            // Badge & Card Overlap
            ZStack(alignment: .top) {
                // Card
                VStack {
                    Text("\(viewModel.score) Point")
                        .font(.system(size: 36, weight: .heavy))
                        .foregroundColor(.white)
                    
                    Text("Correct: \(correctCount) / \(viewModel.totalRounds)")
                        .foregroundColor(.white.opacity(0.7))
                        .font(.system(size: 16))
                    
                    if let res = viewModel.gamificationResult {
                        Spacer().frame(height: 28)
                        SimpleXpDisplay(xp: res.xpGained)
                        Spacer().frame(height: 24)
                        
                        // Accuracy Bar
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.white.opacity(0.1))
                                .frame(height: 6) // Reduced height from 8 to 6
                            
                            Capsule().fill(
                                LinearGradient(colors: [Color(red: 209/255, green: 120/255, blue: 255/255), Color(red: 139/255, green: 76/255, blue: 255/255)], startPoint: .leading, endPoint: .trailing)
                            )
                            .frame(width: max(0, CGFloat(accuracy) * 200)) 
                        }
                        .frame(width: 200, height: 6) // Explicit frame
                    }
                    
                    Spacer().frame(height: 24)
                }
                .padding(.top, 80)
                .padding(.bottom, 44)
                .padding(.horizontal, 32)
                .background(
                    RoundedRectangle(cornerRadius: 28)
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.22), Color.white.opacity(0.08), Color.white.opacity(0.04)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 28)
                        .stroke(LinearGradient(colors: [Color.white.opacity(0.4), Color.white.opacity(0.1)], startPoint: .top, endPoint: .bottom), lineWidth: 1.2)
                )
                .padding(.top, 50)
                
                // Badge Lottie
                LottieView(filename: badgeFilename, loopMode: .playOnce)
                    .frame(width: 250, height: 250)
                    .offset(y: -80)
            }
            .padding(.horizontal, 24)
            
            Spacer()
            
            // Buttons
            Button(action: onPlayAgain) {
                Text("Play Again")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color(red: 184/255, green: 107/255, blue: 255/255))
                    .cornerRadius(18)
            }
            .padding(.horizontal, 24)
            
            Spacer().frame(height: 12)
            
            Button(action: onBack) {
                Text("Back to Menu")
                    .font(.system(size: 16))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(Color.white.opacity(0.3), lineWidth: 1.2)
                    )
            }
            .padding(.horizontal, 24)
            
            Spacer().frame(height: 40)
        }
        .overlay(
             Group {
                 if let res = viewModel.gamificationResult, showReward {
                     GamificationRewardDialog(result: res) {
                         showReward = false
                     }
                 }
             }
        )
    }
    
    var correctCount: Int {
        viewModel.results.filter { $0.isCorrect }.count
    }
    
    var accuracy: Float {
        guard viewModel.totalRounds > 0 else { return 0 }
        return Float(correctCount) / Float(viewModel.totalRounds)
    }
    
    var accuracyText: String {
        return accuracy >= 0.7 ? "🎬 Masterful performance!" : "🍿 Keep watching movies!"
    }
    
    var badgeFilename: String {
        if accuracy >= 0.9 {
            return "gold_badge"
        } else if accuracy >= 0.7 {
            return "silver_badge"
        } else {
            return "bronze_badge"
        }
    }
}

typealias Unit = Void
