import SwiftUI

struct OnlineMultiplayerResultsView: View {
    @ObservedObject var viewModel: OnlineMultiplayerViewModel
    let onExit: () -> Void
    
    var body: some View {
        let myScore = viewModel.isPlayer1 ? viewModel.player1Score : viewModel.player2Score
        let opponentScore = viewModel.isPlayer1 ? viewModel.player2Score : viewModel.player1Score
        let opponentName = viewModel.isPlayer1 ? (viewModel.player2Name ?? "Opponent") : viewModel.player1Name
        
        let isWinner = viewModel.winnerId == viewModel.myPlayerId
        let isTie = viewModel.winnerId == nil
        
        ScrollView {
            VStack(spacing: 24) {
                // Result Header
                VStack(spacing: 12) {
                    if isWinner {
                        Text("🎉 You Won!")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                    } else if isTie {
                        Text("🤝 It's a Tie!")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                    } else {
                        Text("😔 You Lost")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                    }
                    
                    Text("Final Score")
                        .font(.system(size: 18))
                        .foregroundColor(.white.opacity(0.8))
                }
                .padding(.top, 40)
                
                // Scores
                HStack(spacing: 30) {
                    // My Score
                    VStack(spacing: 8) {
                        Text(viewModel.myPlayerName)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                        
                        Text("\(myScore)")
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(
                                isWinner
                                ? Color(red: 0.25, green: 0.72, blue: 1.0).opacity(0.3)
                                : Color.white.opacity(0.1)
                            )
                    )
                    
                    Text("VS")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white.opacity(0.6))
                    
                    // Opponent Score
                    VStack(spacing: 8) {
                        Text(opponentName)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                        
                        Text("\(opponentScore)")
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(
                                !isWinner && !isTie
                                ? Color(red: 0.25, green: 0.72, blue: 1.0).opacity(0.3)
                                : Color.white.opacity(0.1)
                            )
                    )
                }
                .padding(.horizontal, 20)
                
                // Match Details
                VStack(spacing: 12) {
                    Text("Match Details")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    VStack(spacing: 8) {
                        ResultsDetailRow(label: "Rounds", value: "\(viewModel.totalRounds)")
                        ResultsDetailRow(label: "Difficulty", value: viewModel.selectedDifficulty)
                        ResultsDetailRow(label: "Category", value: viewModel.selectedCategory)
                    }
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.white.opacity(0.08))
                )
                .padding(.horizontal, 20)
                
                // Back Button
                Button(action: onExit) {
                    Text("Back to Games")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(Color(red: 0.25, green: 0.72, blue: 1.0))
                        )
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
        }

        .overlay(
            ZStack {
                if let result = viewModel.gamificationResult {
                    Color.black.opacity(0.6).ignoresSafeArea()
                    
                    GamificationRewardDialog(
                        result: result,
                        onDismiss: {
                            // Clear result to hide dialog
                            // viewModel.gamificationResult = nil 
                            // Or just do nothing and let them exit
                        },
                        
                    )
                    .transition(.scale.combined(with: .opacity))
                    .zIndex(10)
                }
            }
        )
    }
}

// MARK: - Detail Row
private struct ResultsDetailRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.7))
            
            Spacer()
            
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
        }
    }
}

