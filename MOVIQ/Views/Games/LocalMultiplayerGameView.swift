import SwiftUI

struct LocalMultiplayerGameView: View {
    @ObservedObject var viewModel: LocalMultiplayerViewModel
    var onBack: () -> Void
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [
                    Color.black,
                    Color(red: 0.23, green: 0.0, blue: 0.27),
                    Color(red: 0.29, green: 0.0, blue: 0.51)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            if viewModel.isLoading {
                LocalGameLoadingView()
            } else if viewModel.showSummary {
                LocalMultiplayerSummaryView(viewModel: viewModel, onExit: {
                    viewModel.resetGameState()
                    onBack()
                })
            } else {
                LocalMultiplayerGameContent(viewModel: viewModel, onExit: {
                    viewModel.resetGameState()
                    onBack()
                })
            }
        }
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
        .onAppear {
            if viewModel.selectedGameMode == "9 Guess" {
                if viewModel.nineGuessQuestions.isEmpty {
                    print("🎬 First time entering 9 Guess → calling startLocalGame()")
                    viewModel.startLocalGame()
                }
            } else {
                if viewModel.questions.isEmpty {
                    print("🎬 First time entering Emoji Movie → calling startLocalGame()")
                    viewModel.startLocalGame()
                }
            }
        }
    }
}

// MARK: - Loading View
private struct LocalGameLoadingView: View {
    var body: some View {
        VStack(spacing: 20) {
            LottieView(filename: "The panda eats popcorn")
                .frame(width: 300, height: 300)
            
            Text("Generating emoji puzzles...")
                .foregroundColor(.white.opacity(0.8))
                .font(.system(size: 15))
        }
    }
}

// MARK: - Game Content
private struct LocalMultiplayerGameContent: View {
    @ObservedObject var viewModel: LocalMultiplayerViewModel
    let onExit: () -> Void
    
    var body: some View {
        if viewModel.selectedGameMode == "9 Guess" {
            // 9 Guess Mode
            if viewModel.currentRoundIndex < viewModel.nineGuessQuestions.count {
                NineGuessGameView(
                    viewModel: viewModel,
                    question: viewModel.nineGuessQuestions[viewModel.currentRoundIndex],
                    onComplete: {
                        viewModel.advanceNineGuessRound()
                    },
                    onBack: onExit
                )
            }
        } else {
            // Emoji Movie Mode
            emojiMovieContent
        }
    }
    
    private var emojiMovieContent: some View {
        let question = viewModel.questions.indices.contains(viewModel.currentRoundIndex) 
            ? viewModel.questions[viewModel.currentRoundIndex] 
            : nil
        let totalRounds = viewModel.selectedRounds
        let currentRound = viewModel.currentRoundIndex + 1
        let currentGroup = viewModel.groups.indices.contains(viewModel.currentPlayerIndex)
            ? viewModel.groups[viewModel.currentPlayerIndex]
            : PlayerGroup(name: "Group", members: [], color: .gray)
        
        return VStack(spacing: 18) {
            // Header
            HStack {
                Button(action: onExit) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                VStack(spacing: 4) {
                    Text("Local Multiplayer")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text("Round \(currentRound) / \(totalRounds)")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.75))
                }
                
                Spacer()
                
                // Invisible spacer to balance the back button
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.clear)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            
            // Current Group
            HStack(spacing: 8) {
                Circle()
                    .fill(currentGroup.color)
                    .frame(width: 12, height: 12)
                Text("🎮 \(currentGroup.name)'s turn")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
            }
            
            Text("Category: \(viewModel.selectedCategory) • Difficulty: \(viewModel.selectedDifficulty)")
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.8))
            
            Spacer()
            
            // Emoji Card
            ZStack {
                RoundedRectangle(cornerRadius: 26)
                    .fill(Color.white.opacity(0.10))
                    .frame(height: 200)
                
                Text(question?.emojis ?? "🤔")
                    .font(.system(size: 60))
                    .lineLimit(2)
            }
            .padding(.horizontal, 20)
            
            Spacer()
            
            // Answer Input
            TextField("Type your answer...", text: $viewModel.userAnswer)
                .textFieldStyle(.plain)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.white.opacity(0.08))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(0.45), lineWidth: 1)
                )
                .foregroundColor(.white)
                .font(.system(size: 16))
                .padding(.horizontal, 20)
                .onSubmit {
                    if !viewModel.userAnswer.isEmpty && !viewModel.isSubmitting {
                        viewModel.submitAnswerAndNext()
                    }
                }
            
            // Submit Button
            let isLastPlayer = viewModel.currentPlayerIndex == viewModel.groups.count - 1
            let isLastRound = viewModel.currentRoundIndex == viewModel.selectedRounds - 1
            
            let buttonLabel = if isLastPlayer && isLastRound {
                "Finish Game"
            } else if isLastPlayer {
                "Next Round"
            } else {
                "Next Player"
            }
            
            Button(action: {
                print("🚀 SUBMIT pressed by \(currentGroup.name) → \(viewModel.userAnswer)")
                viewModel.submitAnswerAndNext()
            }) {
                HStack {
                    if viewModel.isLoading {
                        LottieView(filename: "The panda eats popcorn")
                            .frame(width: 300, height: 300)
                            .scaleEffect(0.8)
                    } else {
                        Text(buttonLabel)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 18)
                        .fill(
                            viewModel.userAnswer.isEmpty || viewModel.isSubmitting
                            ? Color.white.opacity(0.2)
                            : Color(red: 0.72, green: 0.42, blue: 1.0)
                        )
                )
            }
            .disabled(viewModel.userAnswer.isEmpty || viewModel.isSubmitting)
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
    }
}
