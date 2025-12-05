import SwiftUI

struct LocalMultiplayerFlowView: View {
    @StateObject private var viewModel = LocalMultiplayerViewModel()
    @State private var currentStep: MultiplayerStep = .players
    @Environment(\.dismiss) private var dismiss
    
    enum MultiplayerStep {
        case players
        case settings
        case game
    }
    
    var body: some View {
        ZStack {
            switch currentStep {
            case .players:
                LocalMultiplayerPlayersView(
                    viewModel: viewModel,
                    onBack: {
                        viewModel.resetGameState()
                        dismiss()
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

