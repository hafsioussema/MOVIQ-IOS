//
//  VisualQuizView.swift
//  MOVIQ
//
//  Updated by ChatGPT
//

import SwiftUI

struct VisualQuizView: View {
    
    @State private var breathe = false

    
    @StateObject private var vm = VisualQuizViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            

            // Background gradient
            LinearGradient(
                colors: [
                    Color.black,
                    Color(hex: "#3B0A45"),
                    Color(hex: "#4B0082")
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 15) {
                
                header
                
                quizImage
                
                answersSection
                
                
                
                nextButton
                    .padding(.top, 2)
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarHidden(true)
        .task {
            await vm.loadNewQuestion()
        }
    }
}

//
// MARK: - HEADER
//

extension VisualQuizView {
    
    private var header: some View {
        HStack {
            
            // ❌ Custom Close Button
            Button(action: { dismiss() }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundColor(.white.opacity(0.85))
            }
            
            Spacer()
            
            // Title & question index
            VStack(spacing: 4) {
                Text("Visual Quiz")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Question \(vm.questionIndex)/10")
                    .foregroundColor(.white.opacity(0.7))
            }
            
            Spacer()
            
            // Score box
            Text("Score: \(vm.score)")
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.white.opacity(0.7))
                )
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }
}

//
// MARK: - QUIZ IMAGE
//

extension VisualQuizView {
    
    private var quizImage: some View {
        Group {
            if vm.isLoading {
                VStack(spacing: 20) {

                    LottieView(filename: "Movie Loading")
                        .frame(width: 220, height: 220)
                        .offset(y: breathe ? -10 : 10)
                        .animation(.easeInOut(duration: 1.6).repeatForever(),
                                   value: breathe)
                        .onAppear { breathe = true }

                    Text("Loading Visual Quiz…")
                        .foregroundColor(.white.opacity(0.85))
                        .font(.headline)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }


            else if let question = vm.currentQuestion {
                AsyncImage(url: question.imageURL) { phase in
                    switch phase {
                    case .empty:
                        LottieView(filename: "The panda eats popcorn")
                            .frame(width: 150, height: 150)
                    case .success(let img):
                        img.resizable()
                            .scaledToFill()
                            .frame(height: 220)
                            .clipped()
                            .cornerRadius(24)
                            .overlay(
                                RoundedRectangle(cornerRadius: 24)
                                    .stroke(Color.white.opacity(0.25), lineWidth: 1)
                            )
                            .shadow(color: .black.opacity(0.4), radius: 12, y: 8)
                    case .failure:
                        Text("Image unavailable")
                            .foregroundColor(.white)
                    @unknown default:
                        EmptyView()
                    }
                }
            }
            else {
                Text("Error loading question")
                    .foregroundColor(.red)
            }
        }
        .padding(.horizontal, 20)
    }
}

//
// MARK: - ANSWER BUTTONS
//

extension VisualQuizView {
    
    private var answersSection: some View {
        Group {
            if let question = vm.currentQuestion {
                VStack(spacing: 14) {
                    ForEach(question.options, id: \.self) { option in
                        answerButton(option)
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }
    
    private func answerButton(_ option: String) -> some View {
        @State var isPressed = false
        
        let highlight: Color = {
            if let selected = vm.selectedAnswer,
               let correct = vm.isCorrect {
                
                if option == selected && correct { return .green.opacity(1.0) }  // Brighter green
                if option == selected && !correct { return .red.opacity(1.0) }   // Brighter red
                if option == vm.currentQuestion?.correctTitle { return .green.opacity(0.6) }  // Brighter hint
            }
            return Color.white.opacity(0.05)  // Changed to match GameModeCard
        }()
        
        return Button {
            vm.selectAnswer(option)
        } label: {
            Text(option)
                .foregroundColor(.white)
                .font(.system(size: 16, weight: .semibold))  // Changed to semibold
                .multilineTextAlignment(.center)  // Changed to center
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 20)  // Increased for better touch target
                .padding(.horizontal, 16)
                .frame(maxWidth: .infinity)
                .frame(width: UIScreen.main.bounds.width * 0.85)  // Reduced from full width
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.purple.opacity(0.6), lineWidth: 2)  // Purple border like GameModeCard
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(highlight)
                        )
                )
                .scaleEffect(isPressed ? 0.95 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
        .disabled(vm.selectedAnswer != nil)
    }

}

//
// MARK: - NEXT BUTTON
//

extension VisualQuizView {
    
    private var nextButton: some View {
        Group {
            if vm.currentQuestion != nil {
                Button {
                    Task { await vm.nextQuestion() }
                } label: {
                    Text("Next")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            LinearGradient(
                                colors: [Color(hex: "#7D3C98"), Color(hex: "#4B0082")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.35), radius: 10, y: 6)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 20)
            }
        }
    }
}
