import SwiftUI

struct GamesView: View {

    @StateObject private var viewModel = GamesViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                
                VideoBackgroundView(videoName: "background_video")
                    .ignoresSafeArea()

                /* Optional dark overlay so UI looks readable
                LinearGradient(
                    colors: [Color.black.opacity(0.6), Color.black.opacity(0.5)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()*/

                VStack {
                    VStack(spacing: 8) {
                        Image(systemName: "gamecontroller.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 60, height: 60)
                            .foregroundColor(.purple.opacity(0.9))

                        Text("Games")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                    .padding(.top, 40)

                    Spacer()

                    // GRID
                    LazyVGrid(
                        columns: [GridItem(.flexible()), GridItem(.flexible())],
                        spacing: 30
                    ) {
                        ForEach(viewModel.gameModes) { mode in
                            ZStack {
                                GameModeCard(mode: mode) {
                                    viewModel.selectMode(mode)
                                }

                                // Navigation only for Solo mode
                                if mode.title == "Solo" {
                                    NavigationLink(
                                        destination: SoloDifficultyView(),  // your existing view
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
        }
    }
}

struct GameModeCard: View {

    let mode: GameMode
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                
                Image(systemName: mode.iconName)
                    .font(.system(size: 36))
                    .foregroundColor(.white.opacity(0.9))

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
        }
    }
}

struct GamesView_Previews: PreviewProvider {
    static var previews: some View {
        GamesView()
            .preferredColorScheme(.dark)
    }
}
