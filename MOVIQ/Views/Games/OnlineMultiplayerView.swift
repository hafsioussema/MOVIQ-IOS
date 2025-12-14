import SwiftUI

struct OnlineMultiplayerView: View {
    @StateObject private var viewModel = OnlineMultiplayerViewModel()
    @Environment(\.dismiss) private var dismiss
    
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

