//
//  VisualQuizView.swift
//  MOVIQ
//
//  Updated by ChatGPT
//

import SwiftUI
import Combine

struct VisualQuizView: View {
    
    @Environment(\.dismiss) private var dismiss
    @StateObject var viewModel: VisualQuizViewModel
    
    // Allow dependency injection
    init(viewModel: VisualQuizViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    @State private var showQuitDialog = false
    @State private var showRedFlash = false
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                // 1. Background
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
                
                // 2. Main Content
                if viewModel.isLoading {
                    loadingView(geo: geo)
                } else if viewModel.isQuizFinished {
                    // Summary
                    VisualGameSummaryView(
                        viewModel: viewModel,
                        onPlayAgain: { viewModel.restartGame() },
                        onBack: { dismiss() }
                    )
                } else if let errorMessage = viewModel.errorMessage {
                    errorView(message: errorMessage)
                } else {
                    gameplayContent(geo: geo)
                }
                
                // 3. Overlays
                if viewModel.showConfetti {
                    ConfettiOverlay()
                }
                
                if showRedFlash {
                    RedFlashOverlay()
                }
                
                if showQuitDialog {
                    quitDialog
                }
            }
        }
        .navigationBarHidden(true)
        .toolbar(.hidden)
        .onAppear {
            if viewModel.currentQuestion == nil && !viewModel.isLoading {
                Task { await viewModel.loadNewQuestion() }
            }
        }
        .onChange(of: viewModel.isAnswerSubmitted) { submitted in
            if submitted {
                handleAutoAdvance()
            }
        }
        .onChange(of: viewModel.isQuizFinished) { finished in
            if finished {
                // Ensure confetti is hidden when showing summary
                viewModel.showConfetti = false
            }
        }
    }


    // MARK: - Gameplay Content
    private func gameplayContent(geo: GeometryProxy) -> some View {
        let h = geo.size.height
        let w = geo.size.width
        let isSmallScreen = h < 700
        
        // Calculate adaptive sizes based on available space
        let availableHeight = h - 140 // Account for header (~100) + padding
        let imageHeight = min(availableHeight * 0.40, 280)
        let buttonHeight: CGFloat = min((availableHeight * 0.50) / 4.5, 65)
        let fontSize: CGFloat = min(buttonHeight * 0.30, 18)
        
        return VStack(spacing: 0) {
            // 1. Header Area
            VStack(spacing: 10) {
                ZStack(alignment: .center) {
                    // Exit (Left)
                    HStack {
                        Button(action: { showQuitDialog = true }) {
                            Image(systemName: "xmark")
                                .font(.system(size: isSmallScreen ? 20 : 24, weight: .bold))
                                .foregroundColor(.white)
                                .padding(8)
                                .background(Color.white.opacity(0.1))
                                .clipShape(Circle())
                        }
                        Spacer()
                    }
                    
                    // Chips (Center)
                    HStack(spacing: 12) {
                        HeaderChip(
                            text: "Round \(viewModel.currentIndex + 1)/\(viewModel.totalRounds)",
                            icon: "🎬",
                            backgroundColor: Color.white.opacity(0.1)
                        )
                        .scaleEffect(min(1.0, w / 380))
                        
                        HeaderChip(
                            text: "\(viewModel.score)",
                            icon: "Score",
                            backgroundColor: Color.white.opacity(0.12)
                        )
                        .scaleEffect(min(1.0, w / 380))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                
                // Timer
                if viewModel.timeRemaining > 0 {
                    let progress = Double(viewModel.timeRemaining) / 30.0
                    let color: Color = progress > 0.6 ? Color.green : (progress > 0.3 ? Color.orange : Color.red)
                    
                    BELevelTimerBar(progress: progress, color: color)
                        .padding(.horizontal, 20)
                        .frame(height: 8)
                }
            }
            .padding(.bottom, 12)
            
            Spacer(minLength: 8)
            
            // 2. Image Area
            if let question = viewModel.currentQuestion {
                AsyncImage(url: question.imageURL) { phase in
                    switch phase {
                    case .empty:
                        ZStack {
                            Color.white.opacity(0.05)
                            ProgressView().tint(.white)
                        }
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()
                    case .failure:
                        ZStack {
                            Color.white.opacity(0.1)
                            Image(systemName: "photo")
                                .font(.largeTitle)
                                .foregroundColor(.white.opacity(0.3))
                        }
                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(height: imageHeight)
                .frame(maxWidth: .infinity)
                .background(Color.black.opacity(0.2))
                .cornerRadius(20)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1.5)
                )
                .padding(.horizontal, 20)
                .clipped()
                
                Spacer(minLength: 12)
                
                // 3. Options Area
                VStack(spacing: 10) {
                    ForEach(question.options, id: \.self) { option in
                        optionButton(
                            option: option,
                            correctTitle: question.correctTitle,
                            height: buttonHeight,
                            fontSize: fontSize
                        )
                    }
                }
                .padding(.horizontal, 20)
            }
            
            Spacer(minLength: 16)
        }
    }
    
    private func optionButton(option: String, correctTitle: String, height: CGFloat, fontSize: CGFloat) -> some View {
        let isSelected = (viewModel.selectedAnswer == option)
        let isAnswered = viewModel.isAnswerSubmitted
        let isCorrectOption = (option == correctTitle)
        
        var bgColor: Color {
            if isAnswered {
                if isCorrectOption { return Color(red: 0.30, green: 0.69, blue: 0.31).opacity(0.9) }
                if isSelected && !isCorrectOption { return Color(red: 0.90, green: 0.22, blue: 0.21).opacity(0.9) }
            }
            if isSelected { return Color.white.opacity(0.2) }
            return Color.white.opacity(0.1)
        }
        
        return Button(action: {
            if !isAnswered {
                viewModel.submitAnswer(option)
            }
        }) {
            Text(option)
                .font(.system(size: fontSize, weight: .semibold))
                .minimumScaleFactor(0.7)
                .lineLimit(2)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)
                .background(bgColor)
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )
        }
        .disabled(isAnswered)
    }
    
    // MARK: - Logic
    
    private func handleAutoAdvance() {
        let isCorrect = viewModel.isCorrect == true
        
        if !isCorrect {
            // Flash red
            withAnimation { showRedFlash = true }
             let generator = UINotificationFeedbackGenerator()
             generator.notificationOccurred(.error)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                withAnimation { showRedFlash = false }
                viewModel.nextRound()
            }
        } else {
            // Success (Confetti triggered by VM, just wait)
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                viewModel.nextRound()
            }
        }
    }
    
    // MARK: - SubViews
    
    private func loadingView(geo: GeometryProxy) -> some View {
        VStack {
            LottieView(filename: "The panda eats popcorn")
                .frame(width: geo.size.width * 0.7, height: geo.size.width * 0.7)
            Text("Loading question...")
                .foregroundColor(.white.opacity(0.8))
                .font(.system(size: 18, weight: .medium))
        }
    }
    
    private func errorView(message: String) -> some View {
        VStack(spacing: 20) {
            Text("😕")
                .font(.system(size: 64))
            Text(message)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(action: { Task { await viewModel.loadNewQuestion() } }) {
                Text("Try Again")
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(12)
            }
        }
    }
    
    private var quitDialog: some View {
        ZStack {
            Color.black.opacity(0.7).ignoresSafeArea()
                .onTapGesture { /* consume tap */ }
            
            VStack(spacing: 20) {
                Text("Exit Visual Quiz?")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Your progress will not be saved. Are you sure you want to quit?")
                    .font(.system(size: 15))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                
                Spacer().frame(height: 10)
                
                HStack(spacing: 12) {
                    Button(action: { showQuitDialog = false }) {
                        Text("Cancel")
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.2), lineWidth: 1))
                    }
                    
                    Button(action: {
                        showQuitDialog = false
                        dismiss()
                    }) {
                        Text("Exit")
                            .fontWeight(.bold)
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
                LinearGradient(colors: [Color(red: 46/255, green: 0, blue: 79/255), Color(red: 26/255, green: 0, blue: 51/255)], startPoint: .top, endPoint: .bottom)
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

// MARK: - Summary View Adaptation
struct VisualGameSummaryView: View {
    let viewModel: VisualQuizViewModel
    let onPlayAgain: () -> Void
    let onBack: () -> Void
    
    @State private var showReward = true
    
    var body: some View {
        GeometryReader { geo in
            let h = geo.size.height
            let w = geo.size.width
            let isSmallScreen = h < 700
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Spacer().frame(height: h * 0.06)
                    
                    Text("Quiz Results")
                        .font(.system(size: isSmallScreen ? 26 : 32, weight: .heavy))
                        .foregroundColor(.white)
                    
                    Text(accuracyText)
                        .font(.system(size: isSmallScreen ? 15 : 17))
                        .foregroundColor(.white.opacity(0.7))
                        .padding(.top, 4)
                    
                    Spacer().frame(height: h * 0.04)
                    
                    // Badge & Card Overlap
                    ZStack(alignment: .top) {
                        // Card
                        VStack(spacing: 8) {
                            Text("\(viewModel.score) Point")
                                .font(.system(size: isSmallScreen ? 28 : 36, weight: .heavy))
                                .foregroundColor(.white)
                            
                            Text("Correct: \(viewModel.correctCount) / \(viewModel.totalRounds)")
                                .foregroundColor(.white.opacity(0.7))
                                .font(.system(size: isSmallScreen ? 14 : 16))
                            
                            if let res = viewModel.gamificationResult {
                                Spacer().frame(height: 20)
                                SimpleXpDisplay(xp: res.xpGained)
                                Spacer().frame(height: 16)
                                
                                // Accuracy Bar
                                ZStack(alignment: .leading) {
                                    Capsule().fill(Color.white.opacity(0.1))
                                        .frame(height: 6)
                                    
                                    Capsule().fill(
                                        LinearGradient(colors: [Color(red: 209/255, green: 120/255, blue: 255/255), Color(red: 139/255, green: 76/255, blue: 255/255)], startPoint: .leading, endPoint: .trailing)
                                    )
                                    .frame(width: max(0, CGFloat(accuracy) * min(w * 0.5, 200)))
                                }
                                .frame(width: min(w * 0.5, 200), height: 6)
                            }
                            
                            Spacer().frame(height: 16)
                        }
                        .padding(.top, isSmallScreen ? 60 : 80)
                        .padding(.bottom, isSmallScreen ? 32 : 44)
                        .padding(.horizontal, 24)
                        .background(
                            RoundedRectangle(cornerRadius: 24)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.white.opacity(0.22), Color.white.opacity(0.08), Color.white.opacity(0.04)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .stroke(LinearGradient(colors: [Color.white.opacity(0.4), Color.white.opacity(0.1)], startPoint: .top, endPoint: .bottom), lineWidth: 1.2)
                        )
                        .padding(.top, isSmallScreen ? 40 : 50)
                        
                        // Badge Lottie
                        LottieView(filename: badgeFilename, loopMode: .playOnce)
                            .frame(width: min(w * 0.55, 220), height: min(w * 0.55, 220))
                            .offset(y: isSmallScreen ? -60 : -80)
                    }
                    .padding(.horizontal, 24)
                    
                    Spacer().frame(height: h * 0.04)
                    
                    // Buttons
                    Button(action: onPlayAgain) {
                        Text("Play Again")
                            .font(.system(size: isSmallScreen ? 16 : 17, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: isSmallScreen ? 48 : 56)
                            .background(Color(red: 184/255, green: 107/255, blue: 255/255))
                            .cornerRadius(16)
                    }
                    .padding(.horizontal, 24)
                    
                    Spacer().frame(height: 12)
                    
                    Button(action: onBack) {
                        Text("Back to Menu")
                            .font(.system(size: isSmallScreen ? 15 : 16))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: isSmallScreen ? 48 : 56)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.white.opacity(0.3), lineWidth: 1.2)
                            )
                    }
                    .padding(.horizontal, 24)
                    
                    Spacer().frame(height: h * 0.04)
                }
            }
            .overlay(
                 Group {
                     if let res = viewModel.gamificationResult, showReward {
                         GamificationRewardDialog(result: res) {
                             showReward = false
                         }
                     }
                 }
            )
        }
    }
    
    var accuracy: Float {
        guard viewModel.totalRounds > 0 else { return 0 }
        return Float(viewModel.correctCount) / Float(viewModel.totalRounds)
    }
    
    var accuracyText: String {
        return accuracy >= 0.7 ? "🎬 Masterful performance!" : "🍿 Keep watching movies!"
    }
    
    var badgeFilename: String {
        if accuracy >= 0.9 {
            return "gold_badge"
        } else if accuracy >= 0.7 {
            return "silver_badge"
        } else {
            return "bronze_badge"
        }
    }
}
