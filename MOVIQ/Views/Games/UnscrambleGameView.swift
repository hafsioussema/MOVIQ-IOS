import SwiftUI

struct UnscrambleGameView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = UnscrambleGameViewModel()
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
                UnscrambleExitDialog(
                    onDismiss: { showExitDialog = false },
                    onConfirm: { dismiss() }
                )
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            viewModel.loadQuestions()
        }
        .onChange(of: viewModel.feedbackMessage) { message in
            if let message = message {
                if viewModel.isCorrect {
                    // Show confetti for correct answer
                    showConfetti = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                        showConfetti = false
                        viewModel.nextQuestion()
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
    
    private func gameplayContent(question: UnscrambleQuestion) -> some View {
        VStack(spacing: 0) {
            // HEADER (Premium Style)
            ZStack(alignment: .center) {
                // Exit icon (Left)
                HStack {
                    Button(action: { showExitDialog = true }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 32, height: 32)
                    }
                    Spacer()
                }
                
                // Centered Round & Score Chips
                HStack(spacing: 16) {
                    HeaderChip(
                        text: "Round \(viewModel.currentIndex + 1)/\(viewModel.totalQuestions)",
                        icon: "🎬",
                        backgroundColor: Color.white.opacity(0.1)
                    )
                    HeaderChip(
                        text: "\(viewModel.score)",
                        icon: "Score",
                        backgroundColor: Color.white.opacity(0.12)
                    )
                }
            }
            .padding(.horizontal, 22)
            .padding(.top, 16)
            
            Spacer().frame(height: 24)
            
            // Hint Card (at top) - Scrollable
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    Text("HINT:")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white.opacity(0.7))
                    
                    Text(question.hint)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white)
                        .lineSpacing(6)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    Spacer().frame(height: 12)
                    
                    Text("Released: \(question.year)")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Color(red: 1, green: 215/255, blue: 0)) // Gold
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxHeight: 180)
            .padding(20)
            .background(Color.white.opacity(0.1))
            .cornerRadius(22)
            .overlay(
                RoundedRectangle(cornerRadius: 22)
                    .stroke(Color.white.opacity(0.15), lineWidth: 1)
            )
            .padding(.horizontal, 22)
            
            Spacer().frame(height: 24)
            
            // Answer Slots
            Text("Your Answer:")
                .font(.system(size: 15))
                .foregroundColor(.white.opacity(0.7))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 22)
            
            Spacer().frame(height: 12)
            
            AnswerSlotsFlowRow(
                slots: viewModel.answerSlots,
                onSlotTap: { index in
                    viewModel.removeLetter(at: index)
                }
            )
            .padding(.horizontal, 22)
            
            Spacer().frame(height: 24)
            
            // Available Letter Tiles
            Text("Available Letters:")
                .font(.system(size: 15))
                .foregroundColor(.white.opacity(0.7))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 22)
            
            Spacer().frame(height: 12)
            
            LetterTilesGrid(
                tiles: viewModel.availableLetters,
                onTileTap: { index in
                    viewModel.selectLetter(at: index)
                }
            )
            .padding(.horizontal, 22)
            
            Spacer().frame(height: 16)
            
            // Feedback
            if let message = viewModel.feedbackMessage {
                Text(message)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(viewModel.isCorrect ? Color(red: 76/255, green: 175/255, blue: 80/255) : Color(red: 255/255, green: 82/255, blue: 82/255))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 22)
            }
            
            Spacer()
            
            // Action Buttons Row
            HStack(spacing: 12) {
                // Clear Button (weight 1)
                Button(action: {
                    viewModel.clearAnswer()
                }) {
                    Text("Clear")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(18)
                }
                .disabled(viewModel.answerSlots.allSatisfy { $0 == nil || $0 == " " })
                .opacity(viewModel.answerSlots.allSatisfy { $0 == nil || $0 == " " } ? 0.4 : 1.0)
                
                // Submit/Next Button (weight 2)
                let isActionEnabled = viewModel.feedbackMessage != nil || viewModel.isAnswerComplete
                let buttonText = viewModel.feedbackMessage == nil ? "Submit" : "Next"
                
                Button(action: {
                    if viewModel.feedbackMessage == nil {
                        viewModel.submitAnswer()
                    } else {
                        viewModel.nextQuestion()
                    }
                }) {
                    Text(buttonText)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(isActionEnabled ? .white : .white.opacity(0.5))
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            LinearGradient(
                                colors: isActionEnabled ? [
                                    Color(red: 157/255, green: 78/255, blue: 221/255), // 0xFF9D4EDD
                                    Color(red: 120/255, green: 40/255, blue: 180/255)  // 0xFF7828B4
                                ] : [
                                    Color(red: 90/255, green: 48/255, blue: 104/255),  // 0xFF5A3068
                                    Color(red: 60/255, green: 31/255, blue: 74/255)    // 0xFF3C1F4A
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(18)
                        .shadow(color: .black.opacity(0.3), radius: isActionEnabled ? 8 : 2, x: 0, y: 2)
                }
                .disabled(!isActionEnabled)
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 30)
        }
    }
    
    private var gameFinishedScreen: some View {
        UnscrambleGameSummaryView(
            score: viewModel.score,
            total: viewModel.totalQuestions,
            gamificationResult: viewModel.gamificationResult,
            onRestart: { viewModel.restartGame() },
            onQuit: { dismiss() }
        )
    }
}

// MARK: - Answer Slots FlowRow Component (Wrapping Layout)
struct AnswerSlotsFlowRow: View {
    let slots: [String?]
    let onSlotTap: (Int) -> Void
    
    var body: some View {
        FlowLayout(spacing: 8) {
            ForEach(slots.indices, id: \.self) { index in
                if slots[index] == " " {
                    // Larger spacer for word separation
                    Spacer().frame(width: 24)
                } else {
                    AnswerSlot(
                        letter: slots[index],
                        onTap: {
                            if slots[index] != nil {
                                onSlotTap(index)
                            }
                        }
                    )
                }
            }
        }
    }
}

// MARK: - Answer Slot Component
struct AnswerSlot: View {
    let letter: String?
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(letter != nil ? Color(red: 120/255, green: 40/255, blue: 180/255) : Color.white.opacity(0.1))
                RoundedRectangle(cornerRadius: 8)
                    .stroke(letter != nil ? Color.yellow : Color.white.opacity(0.3), lineWidth: 2)
                
                if let letter = letter, letter != " " {
                    Text(letter)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            .frame(width: 32, height: 32)
        }
        .disabled(letter == nil || letter == " ")
    }
}

// MARK: - Letter Tiles Grid Component
struct LetterTilesGrid: View {
    let tiles: [LetterTile]
    let onTileTap: (Int) -> Void
    
    var body: some View {
        let columns = min(6, tiles.count)
        let gridColumns = Array(repeating: GridItem(.flexible(), spacing: 8), count: columns)
        
        LazyVGrid(columns: gridColumns, spacing: 8) {
            ForEach(tiles.indices, id: \.self) { index in
                LetterTileView(
                    letter: tiles[index].letter,
                    isUsed: tiles[index].isUsed,
                    onTap: {
                        if !tiles[index].isUsed {
                            onTileTap(index)
                        }
                    }
                )
            }
        }
        .frame(maxHeight: 250)
    }
}

// MARK: - Letter Tile Component
struct LetterTileView: View {
    let letter: String
    let isUsed: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        isUsed ?
                        LinearGradient(colors: [Color.gray.opacity(0.3)], startPoint: .top, endPoint: .bottom) :
                        LinearGradient(
                            colors: [
                                Color(red: 224/255, green: 224/255, blue: 224/255),
                                Color(red: 189/255, green: 189/255, blue: 189/255)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .shadow(color: isUsed ? .clear : .black.opacity(0.2), radius: isUsed ? 0 : 4, x: 0, y: 2)
                
                Text(letter)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(isUsed ? .white.opacity(0.5) : .black)
            }
            .frame(width: 40, height: 40)
            .opacity(isUsed ? 0.4 : 1.0)
        }
        .disabled(isUsed)
    }
}

// MARK: - Overlays (using existing components from EmojiMovieGamePlayView)

// MARK: - Exit Dialog
struct UnscrambleExitDialog: View {
    let onDismiss: () -> Void
    let onConfirm: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }
            
            VStack(spacing: 24) {
                Text("Exit Unscramble?")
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
struct UnscrambleGameSummaryView: View {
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
