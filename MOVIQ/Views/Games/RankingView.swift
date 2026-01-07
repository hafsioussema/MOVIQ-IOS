import SwiftUI

struct RankingView: View {
    @StateObject private var viewModel = LeaderboardViewModel()
    @Environment(\.dismiss) private var dismiss
    
    let userId: String?
    
    init(userId: String? = nil) {
        self.userId = userId
    }
    
    var body: some View {
        ZStack {
            // Background gradient matching Android
            LinearGradient(
                colors: [
                    Color(red: 0, green: 0, blue: 0), // 0xFF000000
                    Color(red: 36/255, green: 0, blue: 39/255), // 0xFF240027
                    Color(red: 58/255, green: 0, blue: 103/255) // 0xFF3A0067
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                header
                
                Spacer()
                    .frame(height: 20)
                
                // Content
                ScrollView {
                    if viewModel.isLoading {
                        loadingView
                    } else if let error = viewModel.errorMessage {
                        errorView(error)
                    } else if viewModel.leaderboard.isEmpty {
                        emptyView
                    } else {
                        contentView
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
        .onAppear {
            viewModel.loadLeaderboard(userId: userId)
        }
    }
    
    // MARK: - Header
    private var header: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 32))
                    .foregroundColor(.white)
            }
            
            Spacer()
                .frame(width: 8)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Leaderboard")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Emoji Movie Champions")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.7))
            }
            
            Spacer()
            
            Image(systemName: "trophy.fill")
                .font(.system(size: 32))
                .foregroundColor(Color(red: 1.0, green: 0.843, blue: 0.0)) // 0xFFFFD700
        }
    }
    
    // MARK: - Loading View
    private var loadingView: some View {
        VStack {
            Spacer()
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: Color(red: 209/255, green: 120/255, blue: 255/255))) // 0xFFD178FF
                .scaleEffect(1.5)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Error View
    private func errorView(_ message: String) -> some View {
        VStack(spacing: 16) {
            Spacer()
            Text(message)
                .font(.system(size: 16))
                .foregroundColor(.white.opacity(0.8))
            
            Button("Retry") {
                viewModel.refresh(userId: userId)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(Color(red: 184/255, green: 107/255, blue: 255/255)) // 0xFFB86BFF
            .foregroundColor(.white)
            .cornerRadius(8)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Empty View
    private var emptyView: some View {
        VStack {
            Spacer()
            Text("No scores yet. Be the first!")
                .font(.system(size: 16))
                .foregroundColor(.white.opacity(0.7))
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Content View
    private var contentView: some View {
        VStack(spacing: 24) {
            // Top 3 Podium
            let top3 = Array(viewModel.leaderboard.prefix(3))
            if !top3.isEmpty {
                PodiumDisplay(top3: top3, currentUserId: userId)
            }
            
            // Remaining Players
            let remaining = Array(viewModel.leaderboard.dropFirst(3))
            if !remaining.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Other Players")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white.opacity(0.8))
                        .padding(.bottom, 12)
                    
                    VStack(spacing: 8) {
                        ForEach(remaining) { entry in
                            PlayerCard(entry: entry, isCurrentUser: entry.userId == userId)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Podium Display
private struct PodiumDisplay: View {
    let top3: [LeaderboardEntryR]
    let currentUserId: String?
    
    // Arrange as: 2nd, 1st, 3rd
    private var arranged: [LeaderboardEntryR] {
        var result: [LeaderboardEntryR] = []
        if top3.count > 1 { result.append(top3[1]) } // 2nd
        if top3.count > 0 { result.append(top3[0]) } // 1st
        if top3.count > 2 { result.append(top3[2]) } // 3rd
        return result
    }
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 0) {
            ForEach(arranged) { entry in
                PodiumPlayer(entry: entry, isCurrentUser: entry.userId == currentUserId)
            }
        }
    }
}

// MARK: - Podium Player
private struct PodiumPlayer: View {
    let entry: LeaderboardEntryR
    let isCurrentUser: Bool
    
    private var height: CGFloat {
        switch entry.rank {
        case 1: return 140
        case 2: return 120
        case 3: return 100
        default: return 100
        }
    }
    
    private var color: Color {
        switch entry.rank {
        case 1: return Color(red: 1.0, green: 0.843, blue: 0.0) // Gold 0xFFFFD700
        case 2: return Color(red: 0.753, green: 0.753, blue: 0.753) // Silver 0xFFC0C0C0
        case 3: return Color(red: 0.804, green: 0.498, blue: 0.196) // Bronze 0xFFCD7F32
        default: return Color(red: 184/255, green: 107/255, blue: 255/255) // 0xFFB86BFF
        }
    }
    
    var body: some View {
        VStack(spacing: 8) {
            // Crown for 1st place
            if entry.rank == 1 {
                Text("👑")
                    .font(.system(size: 32))
                Spacer()
                    .frame(height: 4)
            }
            
            // Avatar circle
            ZStack {
                Circle()
                    .fill(isCurrentUser ? Color(red: 209/255, green: 120/255, blue: 255/255) : color.opacity(0.3))
                    .frame(width: 60, height: 60)
                
                Text(entry.username.prefix(2).uppercased())
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
            }
            
            Spacer()
                .frame(height: 8)
            
            // Username
            Text(entry.username)
                .font(.system(size: 14, weight: isCurrentUser ? .bold : .regular))
                .foregroundColor(.white)
                .lineLimit(1)
            
            // Score
            Text("\(entry.totalScore) pts")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(color)
            
            Spacer()
                .frame(height: 8)
            
            // Podium base
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(color.opacity(0.3))
                    .frame(height: height)
                
                Text("#\(entry.rank)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
            }
        }
        .frame(width: 100)
    }
}

// MARK: - Player Card
private struct PlayerCard: View {
    let entry: LeaderboardEntryR
    let isCurrentUser: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            // Rank
            Text("#\(entry.rank)")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white.opacity(0.8))
                .frame(width: 40)
            
            // Username
            Text(entry.username)
                .font(.system(size: 16, weight: isCurrentUser ? .bold : .regular))
                .foregroundColor(.white)
            
            Spacer()
            
            // Score and games
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(entry.totalScore) pts")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color(red: 1.0, green: 0.843, blue: 0.0)) // 0xFFFFD700
                
                Text("\(entry.gamesPlayed) games")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.6))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(isCurrentUser 
                      ? Color(red: 209/255, green: 120/255, blue: 255/255).opacity(0.25) // 0xFFD178FF
                      : Color.white.opacity(0.08))
        )
    }
}

#Preview {
    RankingView()
}
