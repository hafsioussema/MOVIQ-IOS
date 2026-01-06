import SwiftUI

struct MiniGamesView: View {
    
    @Environment(\.dismiss) private var dismiss
    @State private var selectedMiniGame: MiniGameType? = nil
    
    enum MiniGameType: Identifiable {
        case solo
        case unscramble
        case replayScene
        case leaderboard
        
        var id: Int { hashValue }
    }
    
    var body: some View {
        ZStack {
            // Background
            // Background
            AuroraBackground()
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                
                // HEADER
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 30, weight: .bold))
                            .foregroundColor(.white.opacity(0.85))
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                
                // TITLE
                VStack(spacing: 6) {
                    Text("Mini Games")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("Fun cinematic challenges")
                        .foregroundColor(.white.opacity(0.7))
                        .font(.system(size: 16))
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 10)
                
                Spacer()
                
                // ⭐ 3 CARDS
                VStack(spacing: 24) {
                    
                    // Emoji Movie
                    miniGameCard(
                        icon: "person.fill",
                        title: "Solo Quiz",
                        subtitle: "Play alone and improve your skills."
                    )
                    .onTapGesture {
                        selectedMiniGame = .solo
                    }
                    
                    // Unscramble
                    miniGameCard(
                        icon: "textformat.abc",
                        title: "Unscramble",
                        subtitle: "Rebuild the movie title"
                    )
                    .onTapGesture {
                        selectedMiniGame = .unscramble
                    }
                    
                    // Replay Scene
                    miniGameCard(
                        icon: "arrow.triangle.2.circlepath",
                        title: "Replay the Scene",
                        subtitle: "Repeat the emoji sequence"
                    )
                    .onTapGesture {
                        selectedMiniGame = .replayScene
                    }
                    
                    // Leaderboard
                    miniGameCard(
                        icon: "trophy.fill",
                        title: "Leaderboard",
                        subtitle: "See top players"
                    )
                    .onTapGesture {
                        selectedMiniGame = .leaderboard
                    }
                }
                .padding(.horizontal, 20)
                
                Spacer()
                Spacer(minLength: 40)
            }
        }
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
        // Navigation to sub mini-games
        .navigationDestination(item: $selectedMiniGame) { game in
            switch game {
            case .solo:
                SoloDifficultyView()
            case .unscramble:
                UnscrambleGameView()
            case .replayScene:
                ReplaySceneGameView()
            case .leaderboard:
                LeaderboardView(userId: AuthService.shared.getUserId())
            }
        }
    }
    
    // MARK: - CARD COMPONENT
    private func miniGameCard(icon: String, title: String, subtitle: String) -> some View {
        HStack(spacing: 16) {
            
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundColor(.white.opacity(0.9))
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
                
                Text(subtitle)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.6))
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white.opacity(0.7))
        }
        .padding(.vertical, 20)
        .padding(.horizontal, 18)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 26)
                .fill(.ultraThinMaterial.opacity(0.35))
                .background(
                    RoundedRectangle(cornerRadius: 26)
                        .fill(Color.white.opacity(0.06))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 26)
                        .stroke(Color.white.opacity(0.25))
                )
        )
    }
}
