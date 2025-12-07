import SwiftUI

// Extension to chunk array into groups (matching Android's chunked function)
extension Array {
    func chunked(into size: Int) -> [[Element]] {
        return stride(from: 0, to: count, by: size).map {
            Array(self[$0..<Swift.min($0 + size, count)])
        }
    }
}

struct GamesView: View {
    @StateObject private var viewModel = GamesViewModel()
    @State private var animateTrophy = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                VideoBackgroundView(videoName: "background_video")
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Top Bar - matching Android structure: Icon | Games | Ranking Button
                    HStack {
                        // Left: Icon
                        Image(systemName: "gamecontroller.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 60, height: 60)
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        // Center: Games Text
                        Text("Games")
                            .font(.system(size: 34, weight: .bold))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        // Right: Floating Ranking Button - navigates to leaderboard (matching Android)
                        NavigationLink(destination: RankingView(userId: AuthService.shared.getUserId())) {
                            ZStack {
                                Circle()
                                    .fill(Color.white.opacity(0.15))
                                    .frame(width: 56, height: 56)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.white.opacity(0.35), lineWidth: 2)
                                    )
                                
                                Image(systemName: "trophy.fill")
                                    .font(.system(size: 28))
                                    .foregroundColor(.yellow)
                            }
                            .scaleEffect(animateTrophy ? 1.08 : 0.92)
                            .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: animateTrophy)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 40)
                    
                    // Spacer matching Android's 160dp
                    Spacer()
                        .frame(height: 160)
                    
                    // Categories in rows of 2 - matching Android structure
                    VStack(spacing: 20) {
                        ForEach(Array(viewModel.modes.chunked(into: 2)), id: \.self) { row in
                            HStack(spacing: 20) {
                                ForEach(row) { mode in
                                    ZStack {
                                        // CARD
                                        GameModeCard(mode: mode) {
                                            viewModel.select(mode: mode)
                                        }
                                        
                                        // Navigation Links
                                        if mode == .emojiGuess {
                                            NavigationLink(
                                                destination: EmojiMovieGameStartView(),
                                                tag: mode,
                                                selection: $viewModel.selectedMode,
                                                label: { EmptyView() }
                                            )
                                            .hidden()
                                        }
                                        
                                        if mode == .visualQuiz {
                                            NavigationLink(
                                                destination: VisualQuizView(),
                                                tag: mode,
                                                selection: $viewModel.selectedMode,
                                                label: { EmptyView() }
                                            )
                                            .hidden()
                                        }
                                        
                                        if mode == .miniGames {
                                            NavigationLink(
                                                destination: MiniGamesView(),
                                                tag: mode,
                                                selection: $viewModel.selectedMode,
                                                label: { EmptyView() }
                                            )
                                            .hidden()
                                        }
                                        
                                        if mode == .multiplayer {
                                            NavigationLink(
                                                destination: MultiplayerSelectionView(),
                                                tag: mode,
                                                selection: $viewModel.selectedMode,
                                                label: { EmptyView() }
                                            )
                                            .hidden()
                                        }
                                    }
                                    .frame(height: 150)
                                }
                                
                                // Add spacer if only one item in row (matching Android)
                                if row.count == 1 {
                                    Spacer()
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer()
                }
            }
            .onAppear {
                animateTrophy = true
            }
        }
    }
}

// GameModeCard matching Android's GameCard styling exactly
struct GameModeCard: View {
    let mode: GameMode
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                Spacer()
                
                // Icon - matching Android's 30dp size
                Image(systemName: mode.icon)
                    .font(.system(size: 30))
                    .foregroundColor(.white)
                
                Spacer()
                
                // Title and Description
                VStack(alignment: .leading, spacing: 4) {
                    Text(mode.title)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(mode.subtitle)
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 22)
                    .fill(Color(red: 164/255, green: 106/255, blue: 245/255).opacity(0.25))
                    .overlay(
                        RoundedRectangle(cornerRadius: 22)
                            .stroke(Color.white.opacity(0.28), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct GamesView_Previews: PreviewProvider {
    static var previews: some View {
        GamesView()
            .preferredColorScheme(.dark)
    }
}
