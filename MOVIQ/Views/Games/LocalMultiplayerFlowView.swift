import SwiftUI

struct LocalMultiplayerFlowView: View {
    @StateObject private var viewModel = LocalMultiplayerViewModel()
    @State private var currentStep: MultiplayerStep = .gameMode
    @Environment(\.dismiss) private var dismiss
    
    enum MultiplayerStep {
        case gameMode
        case players
        case settings
        case game
    }
    
    var body: some View {
        ZStack {
            switch currentStep {
            case .gameMode:
                LocalGameModeSelectionView(
                    viewModel: viewModel,
                    onBack: {
                        viewModel.resetGameState()
                        dismiss()
                    },
                    onModeSelected: {
                        currentStep = .players
                    }
                )
            case .players:
                LocalMultiplayerPlayersView(
                    viewModel: viewModel,
                    onBack: {
                        currentStep = .gameMode
                    },
                    onNext: {
                        currentStep = .settings
                    }
                )
            case .settings:
                LocalMultiplayerSettingsView(
                    viewModel: viewModel,
                    onBack: {
                        currentStep = .players
                    },
                    onStartGame: {
                        currentStep = .game
                    }
                )
            case .game:
                LocalMultiplayerGameView(
                    viewModel: viewModel,
                    onBack: {
                        currentStep = .settings
                    }
                )
            }
        }
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
    }
}

// MARK: - Game Mode Selection View
struct LocalGameModeSelectionView: View {
    @ObservedObject var viewModel: LocalMultiplayerViewModel
    var onBack: () -> Void
    var onModeSelected: () -> Void
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [
                    Color.black,
                    Color(red: 0.23, green: 0.0, blue: 0.27),
                    Color(red: 0.29, green: 0.0, blue: 0.51)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 30) {
                // Header
                HStack {
                    Button(action: onBack) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    Text("Choose Game Mode")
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
                
                // Game Mode Cards
                VStack(spacing: 20) {
                    // Emoji Movie Card
                    LocalGameModeCard(
                        title: "🎬 Emoji Movie",
                        description: "Guess the movie from emojis",
                        isSelected: viewModel.selectedGameMode == "Emoji Movie",
                        onTap: {
                            viewModel.selectedGameMode = "Emoji Movie"
                            onModeSelected()
                        }
                    )
                    
                    // 9 Guess Card
                    LocalGameModeCard(
                        title: "🎯 9 Guess",
                        description: "Find 9 answers in 60 seconds",
                        isSelected: viewModel.selectedGameMode == "9 Guess",
                        onTap: {
                            viewModel.selectedGameMode = "9 Guess"
                            onModeSelected()
                        }
                    )
                }
                .padding(.horizontal, 24)
                
                Spacer()
            }
        }
    }
}

// MARK: - Local Game Mode Card
private struct LocalGameModeCard: View {
    let title: String
    let description: String
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                Text(title)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                
                Text(description)
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.8))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.purple.opacity(0.6), lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}
