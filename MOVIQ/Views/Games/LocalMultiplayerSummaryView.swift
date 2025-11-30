import SwiftUI

struct LocalMultiplayerSummaryView: View {
    @ObservedObject var viewModel: LocalMultiplayerViewModel
    let onExit: () -> Void
    
    var ranking: [(String, Int)] {
        viewModel.scores.sorted { $0.value > $1.value }
    }
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // Fixed Header Section
                VStack(spacing: 12) {
                    // Community Animation
                    LottieView(filename: "Gaming community", loopMode: .playOnce)
                        .frame(height: 160)
                        .padding(.bottom, 10)
                    
                    // Header
                    Text("Game Results")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("Rounds: \(viewModel.selectedRounds) • Players: \(viewModel.players.count)")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.8))
                    
                    // Leaderboard
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Leaderboard")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                        
                        VStack(spacing: 8) {
                            ForEach(ranking, id: \.0) { name, score in
                                PlayerScoreRow(
                                    name: name,
                                    score: score,
                                    maxScore: viewModel.selectedRounds
                                )
                            }
                        }
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 22)
                            .fill(Color.white.opacity(0.08))
                    )
                    .padding(.horizontal, 20)
                }
                .padding(.top, 24)
                .padding(.bottom, 20)
                
                // Scrollable Answers Section
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Text("All Answers")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Text("\(viewModel.history.count) total")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.6))
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    .padding(.bottom, 12)
                    
                    if viewModel.history.isEmpty {
                        Text("No answers recorded")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.5))
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 40)
                            .frame(height: 200)
                    } else {
                        ScrollView {
                            VStack(spacing: 12) {
                                ForEach(viewModel.history) { result in
                                    AnswerResultCard(result: result)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.bottom, 16)
                        }
                    }
                }
                .background(
                    RoundedRectangle(cornerRadius: 22)
                        .fill(Color.white.opacity(0.08))
                )
                .padding(.horizontal, 20)
                
                // Fixed Back Button
                Button(action: onExit) {
                    Text("Back to Games")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(Color(red: 0.72, green: 0.42, blue: 1.0))
                        )
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 24)
            }
        }
    }
}

// MARK: - Player Score Row
private struct PlayerScoreRow: View {
    let name: String
    let score: Int
    let maxScore: Int
    
    var body: some View {
        HStack {
            Text(name)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white)
            
            Spacer()
            
            Text("\(score) / \(maxScore)")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.06))
        )
    }
}

// MARK: - Answer Result Card
private struct AnswerResultCard: View {
    let result: LocalAnswerResult
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Round \(result.roundIndex + 1)")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
                
                Spacer()
                
                Text(result.isCorrect ? "✓ Correct" : "✗ Wrong")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(result.isCorrect ? Color(red: 0.49, green: 0.99, blue: 0.0) : Color(red: 1.0, green: 0.42, blue: 0.42))
            }
            
            Text(result.question.emojis)
                .font(.system(size: 28))
            
            Text("Player: \(result.playerName)")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white)
            
            HStack {
                Text("Answer: ")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.7))
                
                Text(result.userAnswer.isEmpty ? "(no answer)" : result.userAnswer)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.white)
            }
            
            if !result.isCorrect {
                HStack {
                    Text("Correct: ")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.7))
                    
                    Text(result.question.answer)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Color(red: 0.49, green: 0.99, blue: 0.0))
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    result.isCorrect
                    ? Color(red: 0.18, green: 0.31, blue: 0.09).opacity(0.3)
                    : Color(red: 0.36, green: 0.10, blue: 0.10).opacity(0.3)
                )
        )
    }
}

