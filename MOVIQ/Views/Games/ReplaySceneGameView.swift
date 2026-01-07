import SwiftUI

struct ReplaySceneGameView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = ReplaySceneGameViewModel()
    @State private var showRewardDialog = false
    @State private var showRedFlash = false
    @State private var showConfetti = false
    @State private var showExitDialog = false
    
    var body: some View {
        ZStack {
            // Background: Matching Android gradient (0xFF000000 -> 0xFF1E003D -> 0xFF350066)
            LinearGradient(
                colors: [
                    Color(red: 0, green: 0, blue: 0),           // 0xFF000000
                    Color(red: 30/255, green: 0, blue: 61/255), // 0xFF1E003D
                    Color(red: 53/255, green: 0, blue: 102/255)  // 0xFF350066
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            if viewModel.isLoading {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(1.5)
            } else if viewModel.gameFinished {
                gameFinishedScreen
            } else if let question = viewModel.currentQuestion {
                gameplayContent(question: question)
            }
            
            // Overlays
            if showConfetti {
                ConfettiOverlay()
            }
            
            if showRedFlash {
                RedFlashOverlay()
            }
            
            // Reward Dialog
            if let result = viewModel.gamificationResult, showRewardDialog {
                GamificationRewardDialog(result: result) {
                    showRewardDialog = false
                }
            }
            
            // Exit Dialog
            if showExitDialog {
                ReplayExitDialog(
                    onDismiss: { showExitDialog = false },
                    onConfirm: { dismiss() }
                )
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            viewModel.loadQuestions()
        }
        .onChange(of: viewModel.isAnswerCorrect) { isCorrect in
            if let isCorrect = isCorrect {
                if isCorrect {
                    // Show confetti for correct answer
                    showConfetti = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        showConfetti = false
                    }
                } else {
                    // Show red flash for incorrect answer
                    showRedFlash = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                        showRedFlash = false
                    }
                }
            }
        }
        .onChange(of: viewModel.gamificationResult) { result in
            if let result = result {
                if result.levelUp || !result.achievementsUnlocked.isEmpty || result.droppedCard != nil {
                    showRewardDialog = true
                }
            }
        }
    }
    
    private func gameplayContent(question: ReplaySceneQuestion) -> some View {
        VStack(spacing: 0) {
            // HEADER (Premium Style)
            ZStack(alignment: .center) {
                // Exit icon (Left)
                HStack {
                    Button(action: { showExitDialog = true }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 32, height: 32)
                    }
                    Spacer()
                }
                
                // Centered Round & Score Chips
                HStack(spacing: 10) {
                    HeaderChip(
                        text: "Round \(viewModel.currentIndex + 1)/\(viewModel.totalQuestions)",
                        icon: "🎬",
                        backgroundColor: Color.white.opacity(0.08)
                    )
                    HeaderChip(
                        text: "Score \(viewModel.score)",
                        icon: "Score",
                        backgroundColor: Color.white.opacity(0.08)
                    )
                }
            }
            .padding(.horizontal, 22)
            .padding(.top, 16)
            
            Spacer().frame(height: 24)
            
            // "Identify the Movie" Text
            Text("Identify the Movie")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white.opacity(0.7))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 22)
            
            Spacer().frame(height: 16)
            
            // Question Card (Description)
            ScrollView {
                VStack(spacing: 16) {
                    Text("From which movie is this scene?")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color(red: 209/255, green: 120/255, blue: 255/255)) // 0xFFD178FF
                        .padding(.bottom, 12)
                    
                    Text("\"\(question.description)\"")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineSpacing(8)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    Spacer().frame(height: 16)
                    
                    // Year Badge
                    HStack {
                        Text("Year: \(question.year)")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.yellow)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.yellow.opacity(0.2))
                            .cornerRadius(8)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(24)
            }
            .frame(maxHeight: 280)
            .background(
                LinearGradient(
                    colors: [Color.white.opacity(0.1), Color.white.opacity(0.03)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .cornerRadius(26)
            .overlay(
                RoundedRectangle(cornerRadius: 26)
                    .stroke(Color.white.opacity(0.15), lineWidth: 1)
            )
            .padding(.horizontal, 22)
            
            Spacer().frame(height: 24)
            
            // Options List
            VStack(spacing: 12) {
                ForEach(question.options, id: \.self) { option in
                    let isCorrectAnswer = (option == question.correctAnswer)
                    let isSelected = (viewModel.selectedAnswer == option)
                    let isSubmitted = (viewModel.isAnswerCorrect != nil)
                    
                    let backgroundColor: LinearGradient = {
                        if isSubmitted && isCorrectAnswer {
                            return LinearGradient(
                                colors: [Color(red: 76/255, green: 175/255, blue: 80/255).opacity(0.8), Color(red: 46/255, green: 125/255, blue: 50/255).opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        } else if isSubmitted && isSelected && !isCorrectAnswer {
                            return LinearGradient(
                                colors: [Color(red: 239/255, green: 83/255, blue: 80/255).opacity(0.8), Color(red: 198/255, green: 40/255, blue: 40/255).opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        } else {
                            return LinearGradient(
                                colors: [Color.white.opacity(0.08), Color.white.opacity(0.04)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        }
                    }()
                    
                    let borderColor: Color = {
                        if isSubmitted && isCorrectAnswer {
                            return Color(red: 76/255, green: 175/255, blue: 80/255)
                        } else if isSubmitted && isSelected && !isCorrectAnswer {
                            return Color(red: 239/255, green: 83/255, blue: 80/255)
                        } else if isSelected {
                            return Color(red: 209/255, green: 120/255, blue: 255/255) // 0xFFD178FF
                        } else {
                            return Color.white.opacity(0.1)
                        }
                    }()
                    
                    Button(action: {
                        if !isSubmitted {
                            viewModel.selectAnswer(option)
                            viewModel.submitAnswerAndGoNext()
                        }
                    }) {
                        Text(option)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .frame(height: 60)
                            .background(backgroundColor)
                            .cornerRadius(18)
                            .overlay(
                                RoundedRectangle(cornerRadius: 18)
                                    .stroke(borderColor, lineWidth: 1.2)
                            )
                    }
                    .disabled(isSubmitted)
                }
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 30)
            
            Spacer()
        }
    }
    
    private var gameFinishedScreen: some View {
        ReplaySceneGameSummaryView(
            score: viewModel.score,
            total: viewModel.totalQuestions,
            gamificationResult: viewModel.gamificationResult,
            onRestart: { viewModel.restartGame() },
            onQuit: { dismiss() }
        )
    }
}

// MARK: - Exit Dialog
struct ReplayExitDialog: View {
    let onDismiss: () -> Void
    let onConfirm: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }
            
            VStack(spacing: 24) {
                Text("Exit Replay Scene?")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Your progress will not be saved. Are you sure you want to quit?")
                    .font(.system(size: 15))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                
                HStack(spacing: 12) {
                    Button(action: onDismiss) {
                        Text("Cancel")
                            .font(.system(size: 16))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
                            )
                    }
                    
                    Button(action: onConfirm) {
                        Text("Quit")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .background(Color(red: 229/255, green: 57/255, blue: 53/255))
                            .cornerRadius(14)
                    }
                }
            }
            .padding(24)
            .background(
                LinearGradient(
                    colors: [
                        Color(red: 46/255, green: 0, blue: 79/255),
                        Color(red: 26/255, green: 0, blue: 51/255)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .cornerRadius(28)
            .overlay(
                RoundedRectangle(cornerRadius: 28)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1.2)
            )
            .padding(.horizontal, 40)
        }
    }
}

// MARK: - Game Summary View
struct ReplaySceneGameSummaryView: View {
    let score: Int
    let total: Int
    let gamificationResult: GamificationGameResult?
    let onRestart: () -> Void
    let onQuit: () -> Void
    
    @State private var showReward = true
    
    var body: some View {
        GeometryReader { geo in
            let h = geo.size.height
            let w = geo.size.width
            let isSmallScreen = h < 700
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Spacer().frame(height: h * 0.06)
                    
                    Text("Quiz Results")
                        .font(.system(size: isSmallScreen ? 26 : 32, weight: .heavy))
                        .foregroundColor(.white)
                    
                    Text(accuracyText)
                        .font(.system(size: isSmallScreen ? 15 : 17))
                        .foregroundColor(.white.opacity(0.7))
                        .padding(.top, 4)
                    
                    Spacer().frame(height: h * 0.04)
                    
                    // Badge & Card Overlap
                    ZStack(alignment: .top) {
                        // Card
                        VStack(spacing: 8) {
                            Text("\(score) Point")
                                .font(.system(size: isSmallScreen ? 28 : 36, weight: .heavy))
                                .foregroundColor(.white)
                            
                            Text("Correct: \(score / 300) / \(total)")
                                .foregroundColor(.white.opacity(0.7))
                                .font(.system(size: isSmallScreen ? 14 : 16))
                            
                            if let res = gamificationResult {
                                Spacer().frame(height: 20)
                                SimpleXpDisplay(xp: res.xpGained)
                                Spacer().frame(height: 16)
                                
                                // Accuracy Bar
                                let accuracy = Float(score / 300) / Float(total)
                                ZStack(alignment: .leading) {
                                    Capsule().fill(Color.white.opacity(0.1))
                                        .frame(height: 6)
                                    
                                    Capsule().fill(
                                        LinearGradient(colors: [Color(red: 209/255, green: 120/255, blue: 255/255), Color(red: 139/255, green: 76/255, blue: 255/255)], startPoint: .leading, endPoint: .trailing)
                                    )
                                    .frame(width: max(0, CGFloat(accuracy) * min(w * 0.5, 200)))
                                }
                                .frame(width: min(w * 0.5, 200), height: 6)
                            }
                            
                            Spacer().frame(height: 16)
                        }
                        .padding(.top, isSmallScreen ? 60 : 80)
                        .padding(.bottom, isSmallScreen ? 32 : 44)
                        .padding(.horizontal, 24)
                        .background(
                            RoundedRectangle(cornerRadius: 24)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.white.opacity(0.22), Color.white.opacity(0.08), Color.white.opacity(0.04)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .stroke(LinearGradient(colors: [Color.white.opacity(0.4), Color.white.opacity(0.1)], startPoint: .top, endPoint: .bottom), lineWidth: 1.2)
                        )
                        .padding(.top, isSmallScreen ? 40 : 50)
                        
                        // Badge Lottie
                        LottieView(filename: badgeFilename, loopMode: .playOnce)
                            .frame(width: min(w * 0.55, 220), height: min(w * 0.55, 220))
                            .offset(y: isSmallScreen ? -60 : -80)
                    }
                    .padding(.horizontal, 24)
                    
                    Spacer().frame(height: h * 0.04)
                    
                    // Buttons
                    Button(action: onRestart) {
                        Text("Play Again")
                            .font(.system(size: isSmallScreen ? 16 : 17, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: isSmallScreen ? 48 : 56)
                            .background(Color(red: 184/255, green: 107/255, blue: 255/255))
                            .cornerRadius(16)
                    }
                    .padding(.horizontal, 24)
                    
                    Spacer().frame(height: 12)
                    
                    Button(action: onQuit) {
                        Text("Back to Menu")
                            .font(.system(size: isSmallScreen ? 15 : 16))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: isSmallScreen ? 48 : 56)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.white.opacity(0.3), lineWidth: 1.2)
                            )
                    }
                    .padding(.horizontal, 24)
                    
                    Spacer().frame(height: h * 0.04)
                }
            }
            .overlay(
                Group {
                    if let res = gamificationResult, showReward {
                        GamificationRewardDialog(result: res) {
                            showReward = false
                        }
                    }
                }
            )
        }
    }
    
    var accuracy: Float {
        guard total > 0 else { return 0 }
        return Float(score / 300) / Float(total)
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
