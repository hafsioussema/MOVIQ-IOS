import SwiftUI

struct MiniGamesView: View {
    
    @Environment(\.dismiss) private var dismiss
    @State private var selectedMiniGame: MiniGameType? = nil
    
    enum MiniGameType: Identifiable {
        case solo
        case unscramble
        case replayScene
        
        var id: Int { hashValue }
    }
    
    var body: some View {
        ZStack {
            // Background
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                
                // HEADER
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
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
                    
                    // Solo Quiz
                    miniGameCard(
                        icon: "book.fill", // Android: AutoStories
                        title: "Solo Quiz",
                        subtitle: "Play alone and improve your skills."
                    )
                    .contentShape(Rectangle()) // Make full width tappable
                    .onTapGesture {
                        selectedMiniGame = .solo
                    }
                    
                    // Unscramble
                    miniGameCard(
                        icon: "abc", // Android: Abc
                        title: "Unscramble",
                        subtitle: "Rebuild the movie title"
                    )
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selectedMiniGame = .unscramble
                    }
                    
                    // Replay Scene
                    miniGameCard(
                        icon: "arrow.counterclockwise", // Android: Replay
                        title: "Replay the Scene",
                        subtitle: "Repeat the emoji sequence"
                    )
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selectedMiniGame = .replayScene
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
            }
        }
    }
    
    // MARK: - CARD COMPONENT
    private func miniGameCard(icon: String, title: String, subtitle: String) -> some View {
        HStack(spacing: 16) {
            
            Image(systemName: icon)
                .font(.system(size: 32)) // Android size 32dp
                .foregroundColor(.white.opacity(0.9))
                //.frame(width: 40) // Android doesn't fix width, but icon size is 32.
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
                
                Text(subtitle)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.6))
            }
            
            Spacer()
        }
        .padding(.vertical, 20)
        .padding(.horizontal, 18)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 26)
                .fill(Color.white.opacity(0.06)) // Match Android: Color.White.copy(alpha = 0.06f)
        )
    }
}
