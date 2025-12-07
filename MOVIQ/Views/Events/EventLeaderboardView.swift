import SwiftUI

struct EventLeaderboardView: View {
    let eventId: String
    @StateObject private var viewModel = EventsViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                
                if viewModel.isLoadingLeaderboard {
                    ProgressView()
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            if let event = viewModel.eventDetails?.event {
                                Text(event.name)
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(.top)
                            }
                            
                            // Top 3 Podium
                            if viewModel.leaderboard.count >= 3 {
                                PodiumView(
                                    first: viewModel.leaderboard[0],
                                    second: viewModel.leaderboard[1],
                                    third: viewModel.leaderboard[2]
                                )
                            }
                            
                            // Rest of leaderboard
                            ForEach(Array(viewModel.leaderboard.enumerated()), id: \.element.id) { index, entry in
                                if index >= 3 {
                                    LeaderboardEntryView(rank: index + 1, entry: entry)
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Leaderboard")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .foregroundColor(.white)
                    }
                }
            }
            .onAppear {
                viewModel.loadLeaderboard(eventId: eventId)
                viewModel.loadEventDetails(eventId: eventId)
            }
        }
    }
}

struct PodiumView: View {
    let first: LeaderboardEntry
    let second: LeaderboardEntry
    let third: LeaderboardEntry
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 0) {
            // Second place
            PodiumItemView(rank: 2, entry: second, height: 120, color: .gray)
            
            // First place
            PodiumItemView(rank: 1, entry: first, height: 160, color: .yellow)
            
            // Third place
            PodiumItemView(rank: 3, entry: third, height: 100, color: Color(red: 0.8, green: 0.5, blue: 0.2))
        }
        .padding(.horizontal)
    }
}

struct PodiumItemView: View {
    let rank: Int
    let entry: LeaderboardEntry
    let height: CGFloat
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            VStack(spacing: 4) {
                Image(systemName: "person.circle.fill")
                    .font(.system(size: 40))
                    .foregroundColor(color)
                
                Text("Player #\(rank)")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white)
            }
            
            VStack(spacing: 4) {
                Text("\(entry.totalPoints)")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
                
                Text("pts")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.8))
            }
            .frame(width: 80, height: height)
            .background(color.opacity(0.5))
            .cornerRadius(8, corners: [.topLeft, .topRight])
        }
        .frame(width: 100)
    }
}

struct LeaderboardEntryView: View {
    let rank: Int
    let entry: LeaderboardEntry
    
    var body: some View {
        HStack(spacing: 12) {
            // Rank
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.2))
                    .frame(width: 40, height: 40)
                
                Text("#\(rank)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.blue)
            }
            
            // User info
            VStack(alignment: .leading, spacing: 4) {
                Text("Player #\(rank)")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                
                Text("\(entry.correctPredictions)/\(entry.totalPredictions) correct predictions")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            // Points
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(entry.totalPoints)")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.blue)
                
                Text("points")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(16)
    }
}

