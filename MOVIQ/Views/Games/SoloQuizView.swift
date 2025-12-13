import SwiftUI

struct SoloQuizView: View {
    
    @StateObject var vm: SoloQuizViewModel
    @Environment(\.dismiss) var dismiss

    @State private var glowPulse = false
    @State private var showSummary = false
    @State private var shouldRetry = false
    @State private var shouldDismissQuiz = false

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
            
            // Background
            VideoBackgroundView(videoName: "background_video")
                .ignoresSafeArea()
            
            LinearGradient(
                colors: [
                    Color(red: 26/255, green: 0, blue: 40/255).opacity(0.8), // Purple gradient top
                    Color(red: 60/255, green: 0, blue: 97/255).opacity(0.8)  // Purple gradient bottom
                ],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            LiquidGlass()
                .ignoresSafeArea()
                .blendMode(.screen)
                .opacity(0.55)
                .scaleEffect(1.2)
                .offset(y: -60)

            if vm.questions.isEmpty {
                VStack(spacing: 20) {

                    // Lottie animation
                    LottieView(filename: "The panda eats popcorn")
                        .frame(width: 400, height: 400)
                        .opacity(vm.questions.isEmpty ? 1 : 0)       // <-- ADD THIS
                            .animation(.easeInOut(duration: 0.4), value: vm.questions.isEmpty)

                    
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                quizBody
            }

        }
        .alert("Quit Quiz?", isPresented: $vm.showQuitAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Quit", role: .destructive) { dismiss() }
        }
    }



    // MARK: - QUIZ BODY
    private var quizBody: some View {
        VStack(spacing: 25) {

            header
            scoreDisplay
            timerDisplay
            questionBox
            answerButtons

            Spacer()
        }
    }

    // MARK: - UI COMPONENTS
    private var header: some View {
        HStack {
            Button { vm.showQuitAlert = true } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
            }
            Spacer()
            Text("Question \(vm.currentIndex + 1)/\(vm.questions.count)")
                .foregroundColor(.white)
                .font(.headline)
                .fontWeight(.semibold)
            Spacer()
        }
        .padding(.horizontal)
    }

    private var scoreDisplay: some View {
        VStack(alignment: .leading) {
            Text("Score: \(vm.score)")
                .foregroundColor(.white)
                .font(.subheadline)
        }
        .padding(.horizontal)
    }

    private var timerDisplay: some View {
        ZStack {
            Circle()
                .fill(timerColor().opacity(0.35))
                .blur(radius: 18)
                .scaleEffect(glowPulse ? 1.15 : 1.0)
                .animation(.easeInOut(duration: 1).repeatForever(), value: glowPulse)

            Circle()
                .stroke(Color.white.opacity(0.15), lineWidth: 8)

            Circle()
                .trim(from: 0, to: progressValue)
                .stroke(timerColor(), style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.3), value: vm.timeLeft)

            Text("\(vm.timeLeft)s")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.white)
        }
        .frame(width: 95, height: 95)
        .padding(.top, 6)
        .onAppear { glowPulse = true }
    }

    private var questionBox: some View {
        Text(vm.currentQuestion.question)
            .font(.title3)
            .fontWeight(.bold)
            .foregroundColor(.white)
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.white.opacity(0.08))
            .cornerRadius(18)
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            )
            .padding(.horizontal, 20)
    }

    private var answerButtons: some View {
        VStack(spacing: 12) {
            ForEach(vm.currentQuestion.answers, id: \.self) { answer in
                Button { vm.answerTapped(answer) } label: {
                    Text(answer)
                        .foregroundColor(.white)
                        .font(.body)
                        .fontWeight(.semibold)
                        .multilineTextAlignment(.center)
                        .lineLimit(nil)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.vertical, 14)
                        .frame(maxWidth: .infinity)
                        .background(buttonColor(for: answer))
                        .cornerRadius(14)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.white.opacity(0.12), lineWidth: 1)
                        )
                }
                .disabled(vm.disableAnswers)
                .padding(.horizontal, 20)
            }
        }
    }

    // MARK: - COLORS
    func timerColor() -> Color {
        let ratio = Double(vm.timeLeft) / Double(vm.initialTimeForDifficulty())
        if ratio > 0.6 { return .green.opacity(0.8) }
        if ratio > 0.3 { return .yellow.opacity(0.9) }
        if ratio > 0.15 { return .orange.opacity(0.9) }
        return .red.opacity(0.9)
    }

    var progressValue: CGFloat {
        CGFloat(vm.timeLeft) / CGFloat(vm.initialTimeForDifficulty())
    }

    func buttonColor(for answer: String) -> Color {
        if vm.selectedAnswer == nil && vm.isCorrect == nil { return .white.opacity(0.08) }
        if answer == vm.currentQuestion.correctAnswer { return .green.opacity(0.6) }
        if vm.selectedAnswer == answer { return .red.opacity(0.6) }
        return .white.opacity(0.08)
    }
}

struct SoloQuizView_Previews: PreviewProvider {
    static var previews: some View {
        SoloQuizView(vm: .preview)
            .preferredColorScheme(.dark)
    }
}
