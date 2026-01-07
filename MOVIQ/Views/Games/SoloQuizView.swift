import SwiftUI

struct SoloQuizView: View {
    
    @StateObject var vm: SoloQuizViewModel
    @Environment(\.dismiss) var dismiss

    @State private var showSummary = false
    @State private var shouldRetry = false
    @State private var shouldDismissQuiz = false
    @State private var showExitDialog = false
    @State private var showConfetti = false
    @State private var showRedFlash = false
    @State private var answerLocked = false
    @State private var localTimeLeft: Int = 30

    // MARK: - BODY
    var body: some View {
        quizContent
            .navigationBarBackButtonHidden(true)
            .fullScreenCover(isPresented: $showSummary) {
                SoloQuizSummaryView(
                    vm: SoloQuizSummaryViewModel(
                        score: vm.score,
                        correct: vm.correctAnswers,
                        total: vm.questions.count,
                        difficulty: vm.difficulty,
                        timeSpent: vm.totalTimeSpent,
                        onRetry: {
                            DispatchQueue.main.async {
                                shouldRetry = true
                                showSummary = false
                            }
                        },
                        onGoBack: {
                            DispatchQueue.main.async {
                                shouldDismissQuiz = true
                                showSummary = false
                            }
                        }
                    )
                )
                .navigationBarBackButtonHidden(true)
            }
            .onChange(of: shouldRetry) { newValue in
                if newValue {
                    vm.restartQuiz()
                    shouldRetry = false
                }
            }
            .onChange(of: shouldDismissQuiz) { newValue in
                if newValue {
                    vm.quizFinished = false
                    dismiss()
                }
            }
            .onChange(of: vm.quizFinished) { newValue in
                if newValue {
                    showSummary = true
                }
            }
    }

    // MARK: - MAIN QUIZ CONTENT
    private var quizContent: some View {
        ZStack {
            // 1. Base Background
            AuroraBackground()
                .ignoresSafeArea()
            
            // 2. Premium Dark Overlay (Aurora Theme)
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

            if vm.questions.isEmpty {
                // Loading State
                VStack(spacing: 20) {
                    LottieView(filename: "The panda eats popcorn")
                        .frame(width: 400, height: 400)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                quizBody
            }

            // Overlays
            if showRedFlash {
                RedFlashOverlay()
            }
            
            if showConfetti {
                ConfettiOverlay()
            }
            
            // Exit Dialog
            if showExitDialog {
                SoloExitDialog(
                    onDismiss: { showExitDialog = false },
                    onConfirm: { dismiss() }
                )
            }
        }
    }

    // MARK: - QUIZ BODY
    private var quizBody: some View {
        VStack(spacing: 0) {
            // HEADER
            ZStack(alignment: .center) {
                // Exit icon (Left)
        HStack {
                    Button(action: { showExitDialog = true }) {
                Image(systemName: "xmark")
                    .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white.opacity(0.8))
                            .frame(width: 32, height: 32)
                            .background(Color.white.opacity(0.1))
                            .clipShape(Circle())
            }
            Spacer()
                }
                
                // Centered Round & Score Chips
                HStack(spacing: 12) {
                    HeaderChip(
                        text: "Round \(vm.currentIndex + 1)/\(vm.questions.count)",
                        icon: "🎬",
                        backgroundColor: Color.white.opacity(0.1)
                    )
                    HeaderChip(
                        text: "\(vm.score)",
                        icon: "pts",
                        backgroundColor: Color(red: 1, green: 215/255, blue: 0).opacity(0.2) // Gold
                    )
                }
            }
            .padding(.horizontal, 22)
            .padding(.top, 16)
            
            Spacer().frame(height: 20)
            
            // LINEAR TIMER
            SoloQuizTimerBar(
                progress: Double(localTimeLeft) / Double(vm.initialTimeForDifficulty()),
                color: {
                    let timerProgress = Double(localTimeLeft) / Double(vm.initialTimeForDifficulty())
                    if timerProgress > 0.6 { return Color(red: 76/255, green: 175/255, blue: 80/255) }
                    if timerProgress > 0.3 { return Color(red: 255/255, green: 193/255, blue: 7/255) }
                    return Color(red: 244/255, green: 67/255, blue: 54/255)
                }()
            )
            .padding(.horizontal, 22)
            .animation(.linear(duration: 1.0), value: localTimeLeft)
            
            Spacer().frame(height: 30)
            
            // QUESTION CARD
            VStack {
        Text(vm.currentQuestion.question)
                    .font(.system(size: 22, weight: .bold))
            .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .lineSpacing(8)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity)
            .frame(maxHeight: .infinity, alignment: .center)
            .padding(28)
            .background(Color.white.opacity(0.1))
            .cornerRadius(26)
            .overlay(
                RoundedRectangle(cornerRadius: 26)
                    .stroke(Color.white.opacity(0.15), lineWidth: 1)
            )
            .padding(.horizontal, 22)
            
            Spacer().frame(height: 30)

            // OPTIONS LIST
        VStack(spacing: 12) {
            ForEach(vm.currentQuestion.answers, id: \.self) { answer in
                    let isCorrect = (answer == vm.currentQuestion.correctAnswer)
                    let isSelected = (vm.selectedAnswer == answer)
                    
                    // Determine Background Gradient
                    let gradientColors: [Color] = {
                        if answerLocked && isCorrect {
                            return [Color(red: 76/255, green: 175/255, blue: 80/255).opacity(0.8), Color(red: 46/255, green: 125/255, blue: 50/255).opacity(0.8)]
                        } else if answerLocked && isSelected && !isCorrect {
                            return [Color(red: 239/255, green: 83/255, blue: 80/255).opacity(0.8), Color(red: 198/255, green: 40/255, blue: 40/255).opacity(0.8)]
                        } else if !answerLocked && isSelected {
                            return [Color(red: 209/255, green: 120/255, blue: 255/255).opacity(0.6), Color(red: 139/255, green: 76/255, blue: 255/255).opacity(0.6)]
                        } else {
                            return [Color.white.opacity(0.08), Color.white.opacity(0.04)]
                        }
                    }()
                    
                    let borderColor: Color = {
                        if answerLocked && isCorrect {
                            return Color(red: 76/255, green: 175/255, blue: 80/255)
                        } else if answerLocked && isSelected && !isCorrect {
                            return Color(red: 239/255, green: 83/255, blue: 80/255)
                        } else if !answerLocked && isSelected {
                            return Color(red: 209/255, green: 120/255, blue: 255/255) // 0xFFD178FF
                        } else {
                            return Color.white.opacity(0.1)
                        }
                    }()
                    
                    Button(action: {
                        if !answerLocked {
                            // Lock immediately
                            answerLocked = true
                            
                            // Set selected answer in viewModel
                            vm.selectedAnswer = answer
                            
                            // Trigger Effects
                            let correct = (answer == vm.currentQuestion.correctAnswer)
                            if correct {
                                showConfetti = true
                                vm.isCorrect = true
                                vm.score += 300
                                vm.correctAnswers += 1
                            } else {
                                showRedFlash = true
                                vm.isCorrect = false
                            }
                            
                            // Wait 2 seconds for animation, then advance
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                                showConfetti = false
                                showRedFlash = false
                                
                                // Advance to next question
                                let finished = vm.goNext()
                                if !finished {
                                    // Reset for next question
                                    localTimeLeft = vm.initialTimeForDifficulty()
                                    answerLocked = false
                                }
                            }
                        }
                    }) {
                    Text(answer)
                            .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                            .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 20)
                            .frame(height: 56)
                            .background(
                                LinearGradient(
                                    colors: gradientColors,
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(18)
                        .overlay(
                                RoundedRectangle(cornerRadius: 18)
                                    .stroke(borderColor, lineWidth: 1)
                            )
                    }
                    .disabled(answerLocked)
                }
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 40)
        }
        .onAppear {
            // Initialize timer
            localTimeLeft = vm.initialTimeForDifficulty()
            
            // Start explicit timer
            Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
                DispatchQueue.main.async {
                    guard !vm.quizFinished else {
                        timer.invalidate()
                        return
                    }
                    
                    if !answerLocked && localTimeLeft > 0 {
                        localTimeLeft -= 1
                        vm.totalTimeSpent += 1
                    } else if localTimeLeft == 0 && !answerLocked {
                        // Timeout
                        answerLocked = true
                        vm.selectedAnswer = nil
                        showRedFlash = true
                        
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            showRedFlash = false
                            let finished = vm.submitAnswerAndGoNext()
                            if !finished {
                                localTimeLeft = vm.initialTimeForDifficulty()
                                answerLocked = false
                            }
                        }
                    }
                }
            }
        }
        .onChange(of: vm.currentIndex) { _ in
            // Reset states when question changes
            answerLocked = false
            showConfetti = false
            showRedFlash = false
            localTimeLeft = vm.initialTimeForDifficulty()
        }
    }
}

// MARK: - Timer Bar Component
struct SoloQuizTimerBar: View {
    let progress: Double
    let color: Color
    
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                // Background
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(red: 15/255, green: 0, blue: 26/255)) // 0xFF0F001A
                    .frame(height: 12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.white.opacity(0.15), lineWidth: 1)
                    )
                
                // Progress
                RoundedRectangle(cornerRadius: 6)
                    .fill(
                        LinearGradient(
                            colors: [color.opacity(0.7), color],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: max(0, CGFloat(progress.coercedIn(0.01, 1.0)) * geo.size.width), height: 12)
            }
        }
        .frame(height: 12)
    }
}

extension Double {
    func coercedIn(_ min: Double, _ max: Double) -> Double {
        return Swift.max(min, Swift.min(max, self))
    }
}

// MARK: - Exit Dialog
struct SoloExitDialog: View {
    let onDismiss: () -> Void
    let onConfirm: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }
            
            VStack(spacing: 24) {
                Text("Exit Solo Quiz?")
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
                        Text("Exit")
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

struct SoloQuizView_Previews: PreviewProvider {
    static var previews: some View {
        SoloQuizView(vm: .preview)
            .preferredColorScheme(.dark)
    }
}
