import SwiftUI

struct NineGuessGameView: View {
    @ObservedObject var viewModel: LocalMultiplayerViewModel
    let question: NineGuessQuestion
    let onComplete: () -> Void
    let onBack: () -> Void // Added back button callback
    
    @State private var selectedAnswers: Set<String> = []
    @State private var bombHit: String? = nil
    @State private var timeRemaining: Int = 60
    @State private var timer: Timer? = nil
    
    var body: some View {
        let currentGroup = viewModel.groups.indices.contains(viewModel.currentPlayerIndex)
            ? viewModel.groups[viewModel.currentPlayerIndex]
            : PlayerGroup(name: "Group", members: [], color: .gray)
        let currentRound = viewModel.currentRoundIndex + 1
        let totalRounds = viewModel.selectedRounds
        
        return VStack(spacing: 16) {
            // Header with back button
            HStack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                        .padding(8)
                }
                
                Spacer()
                
                VStack(spacing: 4) {
                    Text("Round \(currentRound)/\(totalRounds)")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.7))
                }
                
                Spacer()
                
                // Balance for centering
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.clear)
                    .padding(8)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            
            // Role Indicators - Show which team holds phone and which answers
            let phoneHolderIndex = viewModel.currentPlayerIndex
            let answererIndex = (viewModel.currentPlayerIndex + 1) % viewModel.groups.count
            let phoneHolder = viewModel.groups.indices.contains(phoneHolderIndex) ? viewModel.groups[phoneHolderIndex] : currentGroup
            let answerer = viewModel.groups.indices.contains(answererIndex) ? viewModel.groups[answererIndex] : currentGroup
            
            HStack(spacing: 20) {
                // Phone Holder
                HStack(spacing: 8) {
                    Text("📱")
                        .font(.system(size: 20))
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 4) {
                            Circle()
                                .fill(phoneHolder.color)
                                .frame(width: 8, height: 8)
                            Text("\(phoneHolder.name) holds the phone")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(phoneHolder.color)
                        }
                        Text("Read the question")
                            .font(.system(size: 11))
                            .foregroundColor(phoneHolder.color.opacity(0.7))
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(phoneHolder.color.opacity(0.15))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(phoneHolder.color.opacity(0.4), lineWidth: 1)
                )
                
                // Team Answers
                HStack(spacing: 8) {
                    Text("🗣️")
                        .font(.system(size: 20))
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 4) {
                            Circle()
                                .fill(answerer.color)
                                .frame(width: 8, height: 8)
                            Text("\(answerer.name) answers")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(answerer.color)
                        }
                        Text("\(answerer.playerCount) player\(answerer.playerCount > 1 ? "s" : "")")
                            .font(.system(size: 11))
                            .foregroundColor(answerer.color.opacity(0.7))
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(answerer.color.opacity(0.2))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(answerer.color.opacity(0.5), lineWidth: 1)
                )
            }
            .padding(.horizontal, 20)
            
            // Question and timer
            VStack(spacing: 12) {
                Text(question.question)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
                
                Text(question.category)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.7))
                
                // Enhanced Timer with pulsing animation
                HStack(spacing: 12) {
                    Image(systemName: "timer")
                        .font(.system(size: 24))
                        .foregroundColor(timeRemaining <= 10 ? .red : .white)
                        .scaleEffect(timeRemaining <= 10 ? 1.1 : 1.0)
                        .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true), value: timeRemaining <= 10)
                    
                    Text("\(timeRemaining)s")
                        .font(.system(size: 32, weight: .bold)) // Increased from 24pt
                        .foregroundColor(timeRemaining <= 10 ? .red : .white)
                        .scaleEffect(timeRemaining <= 10 ? 1.05 : 1.0)
                        .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true), value: timeRemaining <= 10)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(timeRemaining <= 10 ? Color.red.opacity(0.15) : Color.white.opacity(0.08))
                        .shadow(color: timeRemaining <= 10 ? Color.red.opacity(0.5) : Color.clear, radius: 12, x: 0, y: 0)
                )
                .padding(.top, 8)
                
                // Enhanced Progress bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.white.opacity(0.2))
                            .frame(height: 8) // Increased from 6pt
                        
                        Capsule()
                            .fill(timeRemaining <= 10 ? Color.red : Color.purple)
                            .frame(width: geo.size.width * (CGFloat(timeRemaining) / 60.0), height: 8)
                            .animation(.linear(duration: 1.0), value: timeRemaining)
                    }
                }
                .frame(height: 8)
                .padding(.horizontal, 20)
            }
            
            // Score display
            HStack {
                Text("Found: \(selectedAnswers.filter { question.correctAnswers.contains($0) }.count)/9")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.green)
                
                Spacer()
                
                if let bomb = bombHit {
                    HStack(spacing: 4) {
                        Text("💣")
                        Text("Bomb!")
                            .foregroundColor(.red)
                    }
                    .font(.system(size: 14, weight: .semibold))
                }
            }
            .padding(.horizontal, 20)
            
            Spacer()
            
            // Answer Grid (3x4)
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(question.allAnswers, id: \.self) { answer in
                    answerButton(answer)
                }
            }
            .padding(.horizontal, 20)
            
            Spacer()
        }
        .onAppear {
            resetRoundState()
            startTimer()
        }
        .onDisappear {
            timer?.invalidate()
        }
        .onChange(of: question.question) { _ in
            // Reset state when question changes (new round)
            resetRoundState()
            startTimer()
        }
    }
    
    private func resetRoundState() {
        selectedAnswers.removeAll()
        bombHit = nil
        timeRemaining = 60
    }
    
    private func answerButton(_ answer: String) -> some View {
        let isSelected = selectedAnswers.contains(answer)
        let isCorrect = question.correctAnswers.contains(answer)
        let isBomb = question.bombAnswers.contains(answer)
        let wasBombHit = bombHit == answer
        
        // Extract color logic to help compiler
        let backgroundColor: Color = {
            if wasBombHit { return Color.red.opacity(0.6) }
            if isSelected && isCorrect { return Color.green.opacity(0.6) }
            if isSelected { return Color.white.opacity(0.2) }
            return Color.white.opacity(0.08)
        }()
        
        let borderColor: Color = {
            if wasBombHit { return Color.red }
            if isSelected && isCorrect { return Color.green }
            return Color.white.opacity(0.3)
        }()
        
        let borderWidth: CGFloat = isSelected ? 2 : 1
        
        return Button(action: {
            handleAnswerTap(answer)
        }) {
            Text(answer)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .padding(.vertical, 16)
                .padding(.horizontal, 8)
                .frame(maxWidth: .infinity, minHeight: 70)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(backgroundColor)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(borderColor, lineWidth: borderWidth)
                )
        }
        .disabled(isSelected)
    }
    
    private func handleAnswerTap(_ answer: String) {
        selectedAnswers.insert(answer)
        
        if question.bombAnswers.contains(answer) {
            // Bomb hit! Stop timer and end round
            bombHit = answer
            timer?.invalidate()
            
            // Show bomb for 1 second then complete
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                completeRound()
            }
        } else if selectedAnswers.filter({ question.correctAnswers.contains($0) }).count == 9 {
            // All 9 correct answers found! Stop timer and end round
            timer?.invalidate()
            completeRound()
        }
        // Otherwise, timer continues running for more answers
    }
    
    private func startTimer() {
        // Invalidate any existing timer first
        timer?.invalidate()
        timer = nil
        
        // Create new timer
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            DispatchQueue.main.async {
                if timeRemaining > 0 {
                    timeRemaining -= 1
                } else {
                    completeRound()
                }
            }
        }
        
        // Add to RunLoop to ensure it fires
        if let timer = timer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }
    
    private func completeRound() {
        timer?.invalidate()
        
        // Calculate score
        let correctCount = selectedAnswers.filter { question.correctAnswers.contains($0) }.count
        let hitBomb = bombHit != nil
        
        // Award points: 10 per correct answer, -5 if hit bomb
        let points = (correctCount * 10) - (hitBomb ? 5 : 0)
        
        // IMPORTANT: Points go to the ANSWERING team (next team), not the phone holder
        let answeringTeamIndex = (viewModel.currentPlayerIndex + 1) % viewModel.groups.count
        if viewModel.groups.indices.contains(answeringTeamIndex) {
            let answeringGroup = viewModel.groups[answeringTeamIndex]
            viewModel.scores[answeringGroup.name] = (viewModel.scores[answeringGroup.name] ?? 0) + points
        }
        
        onComplete()
    }
}
