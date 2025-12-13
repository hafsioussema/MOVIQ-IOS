import SwiftUI

struct ReplaySceneGameView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = ReplaySceneGameViewModel()
    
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
            
            // Confetti overlay
            if viewModel.showConfetti {
                LottieView(filename: "Confetti")
                    .frame(width: 400, height: 400)
                    .allowsHitTesting(false)
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            viewModel.loadQuestions()
        }
    }
    
    private func gameplayContent(question: ReplaySceneQuestion) -> some View {
        VStack(spacing: 20) {
            // Header
            VStack(spacing: 8) {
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
                
                // Timer
                HStack {
                    Text("Time: \(viewModel.timeRemaining)s")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(viewModel.timeRemaining <= 5 ? Color(red: 229/255, green: 57/255, blue: 53/255) : .white)
                    
                    Spacer()
                    
                    Text("⏱️")
                        .font(.system(size: 16))
                }
                .padding(.horizontal, 20)
                
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.white.opacity(0.2))
                            .frame(height: 6)
                        
                        Capsule()
                            .fill(viewModel.timeRemaining <= 5 ? Color(red: 229/255, green: 57/255, blue: 53/255) : Color(red: 209/255, green: 120/255, blue: 255/255))
                            .frame(width: geo.size.width * (CGFloat(viewModel.timeRemaining) / 30.0), height: 6)
                            .animation(.linear(duration: 1.0), value: viewModel.timeRemaining)
                    }
                }
                .frame(height: 6)
                .padding(.horizontal, 20)
            }
            
            Spacer().frame(height: 10)
            
            // Title (Moved out of card)
            Text("Guess the Movie from this Scene:")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white) // Changed from Cyan to White
                .padding(.horizontal, 20)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            // Question Card (Scrollable)
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Text(question.description)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white)
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    Spacer().frame(height: 10)
                    
                    HStack {
                        Text("Year: \(String(question.year))")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                        
                        if let genre = question.genre {
                            Spacer()
                            
                            Text("Genre: \(genre)")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                        }
                    }
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(
                ZStack {
                    Color.white.opacity(0.1)
                    
                    // Green flash for correct answer
                    if viewModel.showConfetti {
                        Color.green.opacity(0.3)
                    }
                    
                    // Red flash for wrong answer
                    if viewModel.showWrongAnswer {
                        Color.red.opacity(0.3)
                    }
                }
            )
            .cornerRadius(12)
            .padding(.horizontal, 20)
            .frame(maxHeight: 250)
            .offset(x: viewModel.shakeOffset)
            .animation(.default, value: viewModel.shakeOffset)
            
            Spacer().frame(height: 10)
            
            // Options
            VStack(spacing: 12) {
                ForEach(question.options, id: \.self) { option in
                    let isSelected = viewModel.selectedAnswer == option
                    
                    Button(action: {
                        viewModel.selectAnswer(option)
                    }) {
                        Text(option)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54) // Fixed height for consistency
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color(red: 60/255, green: 20/255, blue: 90/255)) // Dark Purple Fill
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(
                                        isSelected ? Color.yellow : Color(red: 160/255, green: 100/255, blue: 255/255), // Light Purple Stroke
                                        lineWidth: isSelected ? 3 : 1.5
                                    )
                            )
                    }
                }
            }
            .padding(.horizontal, 20)
            
            Spacer()
            
            // Submit Button
            Button(action: {
                viewModel.submitAnswerAndGoNext()
            }) {
                Text("Submit Answer")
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
            .disabled(viewModel.selectedAnswer == nil)
            .opacity(viewModel.selectedAnswer == nil ? 0.6 : 1.0)
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
    }
    
    private var gameFinishedScreen: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Text("🎬")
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
