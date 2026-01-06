import SwiftUI

struct OnlineMultiplayerView: View {
    @StateObject private var viewModel = OnlineMultiplayerViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            // Background
            // Background
            AuroraBackground()
                .ignoresSafeArea()
            
            switch viewModel.matchStatus {
            case "idle", "searching":
                OnlineMultiplayerMatchmakingView(viewModel: viewModel)
            case "waiting":
                // If we have a join code, we are Hosting a private game.
                // Stay on MatchmakingView to show the QR Code Overlay.
                if viewModel.joinCode != nil {
                    OnlineMultiplayerMatchmakingView(viewModel: viewModel)
                } else {
                    OnlineMultiplayerWaitingView(viewModel: viewModel)
                }
            case "active":
                OnlineMultiplayerGameView(viewModel: viewModel)
            case "finished":
                OnlineMultiplayerGameView(viewModel: viewModel)
            default:
                OnlineMultiplayerMatchmakingView(viewModel: viewModel)
            }
        }
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
    }
}

