import SwiftUI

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
                    // Top Bar with Title and Score
                    HStack {
                        HStack(spacing: 12) {
                            Image(systemName: "gamecontroller.fill")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 40, height: 40)
                                .foregroundColor(.white)
                            
                            Text("Games")
                                .font(.system(size: 34, weight: .bold))
                                .foregroundColor(.white)
                        }
                        
                        Spacer()
                        
                        // Score Circle Button
                        Button(action: {
                            viewModel.openRanking()
                        }) {
                            ZStack {
                                Circle()
                                    .fill(Color.white.opacity(0.2))
                                    .frame(width: 56, height: 56)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.white.opacity(0.3), lineWidth: 2)
                                    )
                                
                                Image(systemName: "trophy.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(.yellow)
                            }
                        }
                        .scaleEffect(animateTrophy ? 1.1 : 1.0)
                        .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: animateTrophy)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 12)
                    .padding(.bottom, 32)
                    
                    Spacer()
                    
                    // GRID - Centered
                    LazyVGrid(
                        columns: [GridItem(.flexible()), GridItem(.flexible())],
                        spacing: 30
                    ) {
                        ForEach(viewModel.modes) { mode in
                            ZStack {
                                // CARD
                                GameModeCard(mode: mode) {
                                    viewModel.select(mode: mode)
                                }
                                
                                // SOLO
                                if mode == .emojiGuess {
                                    NavigationLink(
                                        destination: EmojiMovieGameStartView(),
                                        tag: mode,
                                        selection: $viewModel.selectedMode,
                                        label: { EmptyView() }
                                    )
                                    .hidden()
                                }
                                
                                // VISUAL QUIZ
                                if mode == .visualQuiz {
                                    NavigationLink(
                                        destination: VisualQuizView(),
                                        tag: mode,
                                        selection: $viewModel.selectedMode,
                                        label: { EmptyView() }
                                    )
                                    .hidden()
                                }
                                
                                // MINI GAMES
                                if mode == .miniGames {
                                    NavigationLink(
                                        destination: MiniGamesView(),
                                        tag: mode,
                                        selection: $viewModel.selectedMode,
                                        label: { EmptyView() }
                                    )
                                    .hidden()
                                }
                                
                                // MULTIPLAYER
                                if mode == .multiplayer {
                                    NavigationLink(
                                        destination: LocalMultiplayerFlowView(),
                                        tag: mode,
                                        selection: $viewModel.selectedMode,
                                        label: { EmptyView() }
                                    )
                                    .hidden()
                                }
                            }
                            .frame(height: 200)
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer()
                }
            }
            .sheet(isPresented: $viewModel.showRanking) {
                RankingView()
            }
            .onAppear {
                animateTrophy = true
            }
        }
    }
}

// Your GameModeCard unchanged
struct GameModeCard: View {
    let mode: GameMode
    let action: () -> Void
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                // Icon with special logo for Visual Quiz
                if mode == .visualQuiz {
                    Image(systemName: "film.stack.fill")
                        .font(.system(size: 36))
                        .foregroundColor(.white.opacity(0.9))
                } else {
                    Image(systemName: mode.icon)
                        .font(.system(size: 36))
                        .foregroundColor(.white.opacity(0.9))
                }

                Text(mode.title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text(mode.subtitle)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Spacer()
            }
            .padding(20)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.purple.opacity(0.6), lineWidth: 2)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.white.opacity(0.05))
                    )
            )
            .scaleEffect(isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}

struct GamesView_Previews: PreviewProvider {
    static var previews: some View {
        GamesView()
            .preferredColorScheme(.dark)
    }
}
