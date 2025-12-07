import SwiftUI

struct OnlineMultiplayerGameView: View {
    @ObservedObject var viewModel: OnlineMultiplayerViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            // Background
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
            
            if viewModel.showResults {
                OnlineMultiplayerResultsView(viewModel: viewModel, onExit: {
                    viewModel.reset()
                    dismiss()
                })
            } else {
                OnlineMultiplayerGameplayContent(viewModel: viewModel, onExit: {
                    viewModel.cancelMatch()
                    dismiss()
                })
            }
        }
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
        .onAppear {
            // Start polling for updates
            Task {
                await viewModel.checkMatchStatus()
            }
        }
    }
}

// MARK: - Gameplay Content
private struct OnlineMultiplayerGameplayContent: View {
    @ObservedObject var viewModel: OnlineMultiplayerViewModel
    let onExit: () -> Void
    
    var body: some View {
        let question = viewModel.currentRound < viewModel.questions.count
            ? viewModel.questions[viewModel.currentRound]
            : nil
        
        let myScore = viewModel.isPlayer1 ? viewModel.player1Score : viewModel.player2Score
        let opponentScore = viewModel.isPlayer1 ? viewModel.player2Score : viewModel.player1Score
        let opponentName = viewModel.isPlayer1 ? (viewModel.player2Name ?? "Opponent") : viewModel.player1Name
        
        // Check if I've answered this round
        let myAnswerForRound = viewModel.myAnswers.first { $0.round == viewModel.currentRound }
        let opponentAnswerForRound = viewModel.opponentAnswers.first { $0.round == viewModel.currentRound }
        let bothAnswered = myAnswerForRound != nil && opponentAnswerForRound != nil
        
        VStack(spacing: 18) {
            // Header
            HStack {
                Button(action: onExit) {
                    Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Online Match")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text("Round \(viewModel.currentRound + 1) / \(viewModel.totalRounds)")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.75))
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            
            // Timer
            if viewModel.timeRemaining > 0 && myAnswerForRound == nil {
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
                .padding(.horizontal, 20)
            }
            
            // Opponent Answered Notification
            if myAnswerForRound == nil && opponentAnswerForRound != nil {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .foregroundColor(Color(red: 255/255, green: 193/255, blue: 7/255)) // Amber
                    Text("Opponent has answered!")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(red: 255/255, green: 193/255, blue: 7/255))
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 16)
                .background(Color.black.opacity(0.3))
                .cornerRadius(20)
                .padding(.bottom, 4)
            }
            
            // Scores
            HStack(spacing: 20) {
                // My Score
                VStack(spacing: 4) {
                    Text(viewModel.myPlayerName)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                    
                    Text("\(myScore)")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(red: 0.25, green: 0.72, blue: 1.0).opacity(0.3))
                )
                
                Text("VS")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white.opacity(0.6))
                
                // Opponent Score
                VStack(spacing: 4) {
                    Text(opponentName)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                    
                    Text("\(opponentScore)")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.white.opacity(0.1))
                )
            }
            .padding(.horizontal, 20)
            
            Spacer()
            
            // Emoji Card
            ZStack {
                RoundedRectangle(cornerRadius: 26)
                    .fill(Color.white.opacity(0.10))
                    .frame(height: 200)
                
                Text(question?.emojis ?? "🤔")
                    .font(.system(size: 60))
                    .minimumScaleFactor(0.5)
                    .lineLimit(2)
            }
            .padding(.horizontal, 20)
            
            Spacer()
            
            // Answer Status
            if let myAnswer = myAnswerForRound {
                VStack(spacing: 8) {
                    HStack {
                        Text("Your answer:")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.7))
                        
                        Spacer()
                        
                        Text(myAnswer.isCorrect ? "✓ Correct" : "✗ Wrong")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(myAnswer.isCorrect ? Color(red: 0.49, green: 0.99, blue: 0.0) : Color(red: 1.0, green: 0.42, blue: 0.42))
                    }
                    
                    Text(myAnswer.answer)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(
                            myAnswer.isCorrect
                            ? Color(red: 0.18, green: 0.31, blue: 0.09).opacity(0.3)
                            : Color(red: 0.36, green: 0.10, blue: 0.10).opacity(0.3)
                        )
                )
                .padding(.horizontal, 20)
                
                // Show waiting status
                if !bothAnswered {
                    // I've answered but opponent hasn't
                    HStack(spacing: 8) {
                        LottieView(filename: "The panda eats popcorn")
                            .frame(width: 40, height: 40)
                        Text("Waiting for opponent...")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .padding(.top, 12)
                } else {
                    // Both have answered
                    Text("Waiting for next round...")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.6))
                        .padding(.top, 8)
                }
            } else {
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
                            viewModel.submitAnswer()
                        }
                    }
                    .disabled(viewModel.isSubmitting)
                
                // Submit Button
                Button(action: {
                    viewModel.submitAnswer()
                }) {
                    HStack {
                        if viewModel.isSubmitting {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .scaleEffect(0.8)
                        } else {
                            Text("Submit Answer")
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
                                : Color(red: 0.25, green: 0.72, blue: 1.0)
                            )
                    )
                }
                .disabled(viewModel.userAnswer.isEmpty || viewModel.isSubmitting)
                .padding(.horizontal, 20)
            }
            
            Spacer()
        }
        .onAppear {
            // Start polling for opponent's answers
            if viewModel.matchStatus == "active" {
                viewModel.startPollingStatus()
            }
        }
        .onChange(of: viewModel.currentRound) { _ in
            // Clear answer when round changes
            viewModel.userAnswer = ""
        }
    }
}

