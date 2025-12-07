import SwiftUI

struct UnscrambleGameView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = UnscrambleGameViewModel()
    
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
        }
        .navigationBarHidden(true)
        .onAppear {
            viewModel.loadQuestions()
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
                Text("Score: \(viewModel.score)")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.yellow)
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)
            
            Spacer().frame(height: 20)
            
            // Title & Scrambled Text
            Text("Unscramble This:")
                .font(.system(size: 18))
                .foregroundColor(.white.opacity(0.7))
            
            Text(question.scrambledTitle)
                .font(.system(size: 36, weight: .bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.5)
                .kerning(2)
                .padding(.horizontal, 20)
            
            Spacer().frame(height: 10)
            
            // Hint Card
            VStack(alignment: .leading, spacing: 8) {
                Text("HINT:")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white)
                Text(question.hint)
                    .font(.system(size: 16))
                    .foregroundColor(.white)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white.opacity(0.1))
            .cornerRadius(12)
            .padding(.horizontal, 20)
            
            Spacer().frame(height: 20)
            
            // Input Field
            VStack(alignment: .leading, spacing: 4) {
                Text("Your Answer")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.5))
                    .padding(.leading, 4)
                
                TextField("", text: $viewModel.userAnswer)
                    .padding()
                    .foregroundColor(.white)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(viewModel.userAnswer.isEmpty ? Color.white.opacity(0.5) : Color.yellow, lineWidth: 1)
                    )
            }
            .padding(.horizontal, 20)
            
            Spacer().frame(height: 10)
            
            // Feedback
            if let message = viewModel.feedbackMessage {
                Text(message)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(viewModel.isCorrect ? .green : .red)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            Spacer()
            
            // Action Button
            Button(action: {
                if viewModel.feedbackMessage == nil {
                    viewModel.submitAnswer()
                } else {
                    viewModel.nextQuestion()
                }
            }) {
                Text(viewModel.feedbackMessage == nil ? "Check Answer" : "Next Question")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(
                        LinearGradient(
                            colors: [
                                Color(red: 120/255, green: 40/255, blue: 180/255), // Lighter Purple
                                Color(red: 80/255, green: 20/255, blue: 140/255)   // Darker Purple
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
            }
            .disabled(viewModel.feedbackMessage == nil && viewModel.userAnswer.isEmpty)
            .opacity(viewModel.feedbackMessage == nil && viewModel.userAnswer.isEmpty ? 0.6 : 1.0)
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
