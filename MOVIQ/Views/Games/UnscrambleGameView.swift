import SwiftUI

struct UnscrambleGameView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = UnscrambleGameViewModel()
    @State private var showRewardDialog = false
    
    var body: some View {
        ZStack {
            // Background: App Theme Purple Gradient
            LinearGradient(
                colors: [
                    Color(red: 26/255, green: 0, blue: 40/255), // 0xFF1A0028
                    Color(red: 60/255, green: 0, blue: 97/255)  // 0xFF3C0061
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            if viewModel.isLoading {
                LottieView(filename: "The panda eats popcorn")
                    .frame(width: 300, height: 300)
            } else if viewModel.gameFinished {
                gameFinishedScreen
            } else if let question = viewModel.currentQuestion {
                gameplayContent(question: question)
            }
            
            // Reward Dialog
            if let result = viewModel.gamificationResult, showRewardDialog {
                GamificationRewardDialog(result: result) {
                    showRewardDialog = false
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            viewModel.loadQuestions()
        }
        .onChange(of: viewModel.gamificationResult) { result in
            if let result = result {
                // Only show dialog if something interesting happened
                if result.levelUp || !result.achievementsUnlocked.isEmpty || result.droppedCard != nil {
                    showRewardDialog = true
                }
            }
        }
    }
    
    private func gameplayContent(question: UnscrambleQuestion) -> some View {
        VStack(spacing: 20) {
            // Header
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                }
                Spacer()
                Text("Question \(viewModel.currentIndex + 1)/\(viewModel.totalQuestions)")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.7))
                Spacer().frame(width: 16)
                Text("Score: \(viewModel.score)")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.yellow)
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)
            
            Spacer().frame(height: 24)
            
            // Hint Card (at top) - Scrollable
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    Text("HINT:")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white.opacity(0.7))
                    
                    Spacer().frame(height: 4)
                    
                    Text(question.hint)
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                        .lineSpacing(8)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    Spacer().frame(height: 12)
                    
                    Text("Year: \(String(format: "%d", question.year))")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.yellow)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 4)
            }
            .frame(height: 160)
            .padding(16)
            .background(Color.white.opacity(0.1))
            .cornerRadius(12)
            .padding(.horizontal, 20)
            
            
            // Answer Slots
            Text("Your Answer:")
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.7))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
            
            Spacer().frame(height: 12)
            
            AnswerSlotsGrid(
                slots: viewModel.answerSlots,
                onSlotTap: { index in
                    viewModel.removeLetter(at: index)
                }
            )
            .padding(.horizontal, 20)
            
            Spacer().frame(height: 16)
            
            // Available Letter Tiles
            Text("Available Letters:")
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.7))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
            
            Spacer().frame(height: 12)
            
            LetterTilesGrid(
                tiles: viewModel.availableLetters,
                onTileTap: { index in
                    viewModel.selectLetter(at: index)
                }
            )
            .padding(.horizontal, 20)
            
            Spacer().frame(height: 16)
            
            // Feedback
            if let message = viewModel.feedbackMessage {
                Text(message)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(viewModel.isCorrect ? .green : .red)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            Spacer()
            
            // Action Buttons Row
            HStack(spacing: 12) {
                // Clear Button
                Button(action: {
                    viewModel.clearAnswer()
                }) {
                    Text("Clear")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(16)
                }
                .disabled(viewModel.answerSlots.allSatisfy { $0 == nil || $0 == " " })
                .opacity(viewModel.answerSlots.allSatisfy { $0 == nil || $0 == " " } ? 0.4 : 1.0)
                
                // Submit/Next Button
                Button(action: {
                    if viewModel.feedbackMessage == nil {
                        viewModel.submitAnswer()
                    } else {
                        viewModel.nextQuestion()
                    }
                }) {
                    Text(viewModel.feedbackMessage == nil ? "Submit" : "Next")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            LinearGradient(
                                colors: (viewModel.feedbackMessage != nil || viewModel.isAnswerComplete) ? [
                                    Color(red: 157/255, green: 78/255, blue: 221/255), // 0xFF9D4EDD
                                    Color(red: 120/255, green: 40/255, blue: 180/255)  // 0xFF7828B4
                                ] : [
                                    Color(red: 90/255, green: 48/255, blue: 104/255),
                                    Color(red: 60/255, green: 31/255, blue: 74/255)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .cornerRadius(16)
                        .shadow(color: .black.opacity(0.3), radius: (viewModel.feedbackMessage != nil || viewModel.isAnswerComplete) ? 8 : 2, x: 0, y: 2)
                }
                .disabled(viewModel.feedbackMessage == nil && !viewModel.isAnswerComplete)
                .opacity((viewModel.feedbackMessage == nil && !viewModel.isAnswerComplete) ? 0.6 : 1.0)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
    }
    
    private var gameFinishedScreen: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Text("🎯")
                .font(.system(size: 80))
            
            Text("Game Over!")
                .font(.system(size: 36, weight: .bold))
                .foregroundColor(.white)
            
            VStack(spacing: 10) {
                Text("Final Score")
                    .font(.system(size: 18))
                    .foregroundColor(.white.opacity(0.7))
                
                Text("\(viewModel.score)")
                    .font(.system(size: 64, weight: .bold))
                    .foregroundColor(.white)
                
                // XP Display
                if let result = viewModel.gamificationResult {
                    SimpleXpDisplay(xp: result.xpGained)
                        .transition(.scale.combined(with: .opacity))
                } else if viewModel.gameFinished {
                    ProgressView().tint(.white)
                }
            }
            .padding(.vertical, 20)
            
            Spacer()
            
            // Replay Button
            Button(action: { 
                viewModel.restartGame()
            }) {
                HStack {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 18, weight: .bold))
                    Text("Play Again")
                        .font(.system(size: 18, weight: .bold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    LinearGradient(
                        colors: [
                            Color(red: 120/255, green: 40/255, blue: 180/255),
                            Color(red: 80/255, green: 20/255, blue: 140/255)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
            }
            .padding(.horizontal, 30)
            
            // Back Button
            Button(action: { dismiss() }) {
                Text("Back to Menu")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white.opacity(0.7))
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(16)
            }
            .padding(.horizontal, 30)
            .padding(.bottom, 40)
        }
    }
}

// MARK: - Answer Slots Grid Component
struct AnswerSlotsGrid: View {
    let slots: [String?]
    let onSlotTap: (Int) -> Void
    
    var body: some View {
        // Group slots by words (split by space markers)
        let wordGroups = splitIntoWords(slots: slots)
        
        VStack(spacing: 12) {
            ForEach(wordGroups.indices, id: \.self) { wordIndex in
                HStack(spacing: 8) {
                    ForEach(wordGroups[wordIndex], id: \.index) { slotPair in
                        AnswerSlot(
                            letter: slotPair.letter,
                            onTap: {
                                if slotPair.letter != nil && slotPair.letter != " " {
                                    onSlotTap(slotPair.index)
                                }
                            }
                        )
                    }
                }
            }
        }
    }
    
    private func splitIntoWords(slots: [String?]) -> [[(index: Int, letter: String?)]] {
        var words: [[(index: Int, letter: String?)]] = []
        var currentWord: [(index: Int, letter: String?)] = []
        
        for (index, letter) in slots.enumerated() {
            if letter == " " {
                if !currentWord.isEmpty {
                    words.append(currentWord)
                    currentWord = []
                }
            } else {
                currentWord.append((index, letter))
            }
        }
        
        if !currentWord.isEmpty {
            words.append(currentWord)
        }
        
        return words
    }
}

// MARK: - Answer Slot Component
struct AnswerSlot: View {
    let letter: String?
    let onTap: () -> Void
    
    var body: some View {
        if letter == " " {
            Spacer().frame(width: 12)
        } else {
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
            .disabled(letter == nil)
        }
    }
}

// MARK: - Letter Tiles Grid Component
struct LetterTilesGrid: View {
    let tiles: [LetterTile]
    let onTileTap: (Int) -> Void
    
    private let columns: [GridItem] = Array(repeating: GridItem(.flexible(), spacing: 8), count: 6)
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: 8) {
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
                    .shadow(color: isUsed ? .clear : .black.opacity(0.2), radius: 4, x: 0, y: 2)
                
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
