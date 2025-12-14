//
//  VisualQuizView.swift
//  MOVIQ
//
//
//  VisualQuizView.swift
//  MOVIQ
//
//  Updated by ChatGPT
//

import SwiftUI

struct VisualQuizView: View {
    @StateObject private var vm = VisualQuizViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var showExitDialog = false
    @State private var showRewardDialog = false
    
    var body: some View {
        ZStack {
            // Background: Matches Android Gradient (Black -> #240027 -> #3A0067)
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
            
            if vm.isLoading {
                VStack(spacing: 20) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(1.5)
                    Text("Loading Visual Quiz...")
                        .foregroundColor(.white.opacity(0.8))
                }
            } else if vm.isQuizFinished {
                summarySection
            } else if let errorMessage = vm.errorMessage {
                errorSection(message: errorMessage)
            } else if let question = vm.currentQuestion {
                gameplayContent(question: question)
            }
            
            // Reward Dialog
            if let result = vm.gamificationResult, showRewardDialog {
                GamificationRewardDialog(result: result) {
                    showRewardDialog = false
                }
            }
            
            // Exit Confirmation Dialog
            if showExitDialog {
                Color.black.opacity(0.6).ignoresSafeArea()
                
                VStack(spacing: 20) {
                    Text("Exit Quiz?")
                        .font(.title3.bold())
                        .foregroundColor(.white)
                    
                    Text("Are you sure you want to quit the visual quiz?")
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                    
                    HStack(spacing: 16) {
                        Button("Cancel") { showExitDialog = false }
                            .foregroundColor(.white)
                        
                        Button("Exit") {
                            showExitDialog = false
                            dismiss()
                        }
                        .foregroundColor(.red)
                    }
                    .font(.headline)
                }
                .padding(24)
                .background(Color(red: 26/255, green: 26/255, blue: 26/255))
                .cornerRadius(16)
                .padding(.horizontal, 40)
            }
        }
        .navigationBarHidden(true)
        .task {
            await vm.loadNewQuestion()
        }
        .onChange(of: vm.gamificationResult) { result in
            if let result = result {
                if result.levelUp || !result.achievementsUnlocked.isEmpty || result.droppedCard != nil {
                    showRewardDialog = true
                }
            }
        }
    }
    
    // MARK: - Sections
    
    private func gameplayContent(question: VisualQuizQuestion) -> some View {
        VStack(spacing: 20) {
            // Header
            HStack(alignment: .center) {
                Button(action: { showExitDialog = true }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                VStack(spacing: 4) {
                    Text("Visual Quiz")
                        .font(.headline)
                        .foregroundColor(.white)
                        .fontWeight(.bold)
                    
                    Text("Question \(vm.questionIndex)/\(vm.maxQuestions)")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                }
                
                Spacer()
                
                Text("Score: \(vm.score)")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.3))
                    .cornerRadius(12)
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)
            
            Spacer().frame(height: 10)
            
            // Image
            AsyncImage(url: question.imageURL) { phase in
                switch phase {
                case .empty:
                    ProgressView().tint(.white)
                        .frame(height: 220)
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(height: 220)
                        .frame(maxWidth: .infinity)
                        .clipped()
                        .cornerRadius(22)
                case .failure:
                    Image(systemName: "photo")
                        .font(.largeTitle)
                        .foregroundColor(.gray)
                        .frame(height: 220)
                @unknown default:
                    EmptyView()
                }
            }
            .background(Color.black.opacity(0.2))
            .cornerRadius(22)
            .padding(.horizontal, 20)
            
            Spacer().frame(height: 10)
            
            // Options
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(question.options, id: \.self) { option in
                        // Logic:
                        // 1. If this option is SELECTED:
                        //    - Correct? Green
                        //    - Wrong? Red
                        // 2. If this option is NOT selected, but is the CORRECT answer, and the user picked WRONG:
                        //    - Show Green (Reveal)
                        // 3. Otherwise default state.
                        
                        let isSelected = (vm.selectedAnswer == option)
                        let isCorrectAnswer = (option == question.correctTitle)
                        let isUserWrong = (vm.selectedAnswer != nil && vm.isCorrect == false)
                        
                        var bgColor: Color {
                            if isSelected {
                                return (vm.isCorrect == true) ? Color.green : Color.red
                            }
                            if isUserWrong && isCorrectAnswer {
                                return Color.green.opacity(0.8) // Reveal correct
                            }
                            if vm.selectedAnswer != nil {
                                return Color.white.opacity(0.1) // Dim others
                            }
                            return Color.white.opacity(0.12) // Default
                        }
                        
                        Button(action: {
                            vm.submitAnswer(option)
                        }) {
                            Text(option)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding()
                                .background(bgColor)
                                .cornerRadius(18)
                        }
                        .disabled(vm.selectedAnswer != nil)
                    }
                }
                .padding(.horizontal, 20)
            }
            
            Spacer()
        }
    }
    
    private var summarySection: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Text(vm.score >= vm.maxQuestions / 2 ? "🏆" : "🍿")
                .font(.system(size: 80))
            
            Text("Quiz Completed!")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
            
            VStack(spacing: 8) {
                Text("Your Score")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
                
                Text("\(vm.correctCount) / \(vm.maxQuestions)")
                    .font(.system(size: 48, weight: .black))
                    .foregroundColor(Color(red: 184/255, green: 107/255, blue: 255/255))
                
                if let result = vm.gamificationResult {
                    SimpleXpDisplay(xp: result.xpGained)
                } else {
                    ProgressView().tint(Color(red: 184/255, green: 107/255, blue: 255/255))
                }
            }
            .padding(.vertical, 24)
            .padding(.horizontal, 40)
            .background(Color.white.opacity(0.1))
            .cornerRadius(20)
            
            Spacer()
            
            Button(action: {
                Task { await vm.resetQuiz() }
            }) {
                Text("Play Again")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color(red: 184/255, green: 107/255, blue: 255/255))
                    .cornerRadius(18)
            }
            .padding(.horizontal, 20)
            
            Button(action: { dismiss() }) {
                Text("Back to Menu")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(18)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
    }
    
    private func errorSection(message: String) -> some View {
        VStack(spacing: 20) {
            Text("😕")
                .font(.system(size: 64))
            
            Text(message)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            Button(action: {
                Task { await vm.loadNewQuestion() }
            }) {
                Text("Try Again")
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(8)
            }
        }
    }
}
