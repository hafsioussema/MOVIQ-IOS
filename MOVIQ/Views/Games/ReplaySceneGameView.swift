import SwiftUI

struct ReplaySceneGameView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = ReplaySceneGameViewModel()
    @State private var showRewardDialog = false
    
    var body: some View {
        ZStack {
            // Background: Matches Android Gradient (0xFF1A0028 -> 0xFF3C0061)
            LinearGradient(
                colors: [
                    Color(red: 26/255, green: 0, blue: 40/255), // #1A0028
                    Color(red: 60/255, green: 0, blue: 97/255)  // #3C0061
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
            
            // Confetti overlay
            if viewModel.showConfetti {
                LottieView(filename: "Confetti")
                    .frame(width: 400, height: 400)
                    .allowsHitTesting(false)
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
    
    private func gameplayContent(question: ReplaySceneQuestion) -> some View {
        VStack(spacing: 20) {
            // Header
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                }
                Spacer()
                Text("Score: \(viewModel.score)")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.yellow)
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)
            
            // "Guess the Movie..." Text
            Text("Guess the Movie from this Scene:")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Spacer().frame(height: 10)
            
            // Question Card (Description)
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Text(question.description)
                        .font(.system(size: 18, weight: .regular))
                        .foregroundColor(.white)
                        .lineSpacing(6) // Approx LineHeight 28sp
                        .fixedSize(horizontal: false, vertical: true)
                    
                    Spacer().frame(height: 12)
                    
                    HStack {
                        Text("Year: \(String(question.year))")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.yellow)
                        
                        Spacer()
                    }
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(Color.white.opacity(0.1))
            .cornerRadius(16)
            .padding(.horizontal, 20)
            .frame(maxHeight: 250)
            
            Spacer().frame(height: 24)
            
            // Options List
            VStack(spacing: 12) {
                ForEach(question.options, id: \.self) { option in
                    // Logic for coloring matching Android
                    let isCorrectAnswer = (option == question.correctAnswer)
                    let isSelected = (viewModel.selectedAnswer == option)
                    let isSubmitted = (viewModel.showConfetti || viewModel.showWrongAnswer)
                    
                    var backgroundColor: Color {
                        if isSubmitted && isCorrectAnswer { return Color.green.opacity(0.8) }
                        if isSubmitted && isSelected && !isCorrectAnswer { return Color.red.opacity(0.8) }
                        if isSelected { return Color.white.opacity(0.2) }
                        return Color.white.opacity(0.1)
                    }
                    
                    var borderColor: Color {
                        if isSubmitted && isCorrectAnswer { return Color.green }
                        if isSubmitted && isSelected && !isCorrectAnswer { return Color.red }
                        if isSelected { return Color.yellow }
                        return Color.clear
                    }
                    
                    Button(action: {
                        if !isSubmitted {
                            viewModel.selectAnswer(option)
                            viewModel.submitAnswerAndGoNext()
                        }
                    }) {
                        HStack {
                            Text(option)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 20)
                            Spacer()
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 60)
                        .background(backgroundColor)
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(borderColor, lineWidth: 1)
                        )
                    }
                    .disabled(isSubmitted)
                }
            }
            .padding(.horizontal, 20)
            
            Spacer()
        }
    }
    
    private var gameFinishedScreen: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Text(viewModel.score > 600 ? "🏆" : "🍿")
                .font(.system(size: 80))
            
            Text("Game Over!")
                .font(.system(size: 36, weight: .bold))
                .foregroundColor(.white)
            
            Spacer().frame(height: 20)
            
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
                } else {
                     // Empty placeholder to maintain layout
                     Text(" ").font(.system(size: 20))
                }
            }
            .padding(.vertical, 24)
            .padding(.horizontal, 40)
            .background(Color.white.opacity(0.1))
            .cornerRadius(24)
            
            Spacer()
            
            // Play Again Button
            Button(action: { 
                viewModel.restartGame()
            }) {
                Text("Play Again")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color(red: 120/255, green: 40/255, blue: 180/255))
                    .cornerRadius(18)
            }
            .padding(.horizontal, 30)
            
            Spacer().frame(height: 16)
            
            // Back Button
            Button(action: { dismiss() }) {
                Text("Back to Menu")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(18)
            }
            .padding(.horizontal, 30)
            .padding(.bottom, 30)
        }
    }
}
