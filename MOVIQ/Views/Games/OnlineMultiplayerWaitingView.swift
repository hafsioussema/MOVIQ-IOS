import SwiftUI

struct OnlineMultiplayerWaitingView: View {
    @ObservedObject var viewModel: OnlineMultiplayerViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            // Background
            // Background
            AuroraBackground()
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                // Header
                HStack {
                    Button(action: {
                        viewModel.cancelMatch()
                        dismiss()
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    Text("Finding Opponent")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    // Balance for centering
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.clear)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                
                Spacer()
                
                // Searching Animation
                VStack(spacing: 20) {
                    LottieView(filename: "The panda eats popcorn")
                        .frame(width: 250, height: 250)
                    
                    Text("Searching for opponent...")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                    
                    Text("Match settings:")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.6))
                        .padding(.top, 8)
                    
                    VStack(spacing: 8) {
                        OnlineMatchInfoRow(label: "Rounds", value: "\(viewModel.selectedRounds)")
                        OnlineMatchInfoRow(label: "Difficulty", value: viewModel.selectedDifficulty)
                        OnlineMatchInfoRow(label: "Category", value: viewModel.selectedCategory)
                    }
                    .padding(.top, 12)
                }
                
                Spacer()
                
                NebulaButton(
                    title: "Cancel",
                    isSecondary: true,
                    action: {
                        viewModel.cancelMatch()
                        dismiss()
                    }
                )
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
        .onAppear {
            // Start polling if not already started
            if viewModel.matchStatus == "waiting" {
                Task {
                    await viewModel.checkMatchStatus()
                }
            }
        }
    }
}

// MARK: - Info Row
private struct OnlineMatchInfoRow: View
 {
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
        .padding(.horizontal, 40)
    }
}

