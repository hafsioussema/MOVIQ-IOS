import SwiftUI

struct LocalMultiplayerSummaryView: View {
    @ObservedObject var viewModel: LocalMultiplayerViewModel
    let onExit: () -> Void
    
    var ranking: [(String, Int)] {
        viewModel.scores.sorted { $0.value > $1.value }
    }
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // Fixed Header Section
                VStack(spacing: 12) {
                    // Community Animation
                    LottieView(filename: "Gaming community", loopMode: .playOnce)
                        .frame(height: 160)
                        .padding(.bottom, 10)
                    
                    // Header
                    Text("Game Results")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("Rounds: \(viewModel.selectedRounds) • Groups: \(viewModel.groups.count)")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.8))
                    
                }
                .padding(.top, 24)
                .padding(.bottom, 20)
                
                // Podium Display
                HStack(alignment: .bottom, spacing: 12) {
                    // Left Column: 2nd Place (or Spacer if single player)
                    if ranking.count >= 2 {
                        PodiumPosition(
                            place: 2,
                            groupName: ranking[1].0,
                            score: ranking[1].1,
                            maxScore: viewModel.selectedRounds,
                            color: viewModel.groups.first(where: { $0.name == ranking[1].0 })?.color ?? .gray,
                            playerCount: viewModel.groups.first(where: { $0.name == ranking[1].0 })?.playerCount ?? 0,
                            height: 120
                        )
                    } else {
                        Spacer()
                    }
                    
                    // Center Column: 1st Place
                    if ranking.count >= 1 {
                        PodiumPosition(
                            place: 1,
                            groupName: ranking[0].0,
                            score: ranking[0].1,
                            maxScore: viewModel.selectedRounds,
                            color: viewModel.groups.first(where: { $0.name == ranking[0].0 })?.color ?? .gray,
                            playerCount: viewModel.groups.first(where: { $0.name == ranking[0].0 })?.playerCount ?? 0,
                            height: 160
                        )
                    }
                    
                    // Right Column: 3rd Place (or Spacer if single player)
                    if ranking.count >= 3 {
                        PodiumPosition(
                            place: 3,
                            groupName: ranking[2].0,
                            score: ranking[2].1,
                            maxScore: viewModel.selectedRounds,
                            color: viewModel.groups.first(where: { $0.name == ranking[2].0 })?.color ?? .gray,
                            playerCount: viewModel.groups.first(where: { $0.name == ranking[2].0 })?.playerCount ?? 0,
                            height: 90
                        )
                    } else if ranking.count == 1 {
                        Spacer()
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 20)
                
                // Fixed Back Button
                Button(action: onExit) {
                    Text("Back to Games")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(Color(red: 0.72, green: 0.42, blue: 1.0))
                        )
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 24)
            }
        }
    }
}

// MARK: - Podium Position
private struct PodiumPosition: View {
    let place: Int
    let groupName: String
    let score: Int
    let maxScore: Int
    let color: Color
    let playerCount: Int
    let height: CGFloat
    
    var trophy: String {
        switch place {
        case 1: return "🥇"
        case 2: return "🥈"
        case 3: return "🥉"
        default: return "\(place)"
        }
    }
    
    var medalColor: Color {
        switch place {
        case 1: return Color(red: 1.0, green: 0.84, blue: 0.0) // Gold
        case 2: return Color(red: 0.75, green: 0.75, blue: 0.75) // Silver
        case 3: return Color(red: 0.8, green: 0.5, blue: 0.2) // Bronze
        default: return .gray
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Team name above podium
            Text(groupName)
                .font(.system(size: place == 1 ? 18 : 15, weight: .bold))
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.bottom, 8)
            
            // Avatar/Icon placeholder (using color circle for now)
            Circle()
                .fill(color)
                .frame(width: place == 1 ? 50 : 40, height: place == 1 ? 50 : 40)
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.3), lineWidth: 2)
                )
                .padding(.bottom, 12)
            
            // Pentagon Shield with place number
            ZStack {
                // Pentagon shape (approximated with rounded rectangle for simplicity)
                PentagonShape()
                    .fill(medalColor)
                    .frame(width: place == 1 ? 120 : 90, height: place == 1 ? 110 : 85)
                    .shadow(color: medalColor.opacity(0.5), radius: 10, x: 0, y: 5)
                
                // Place number
                Text("\(place)")
                    .font(.system(size: place == 1 ? 56 : 44, weight: .black))
                    .foregroundColor(.white)
            }
            .padding(.bottom, 16)
            
            // Score
            Text("\(score)")
                .font(.system(size: place == 1 ? 28 : 22, weight: .bold))
                .foregroundColor(.white)
            
            // Podium base
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.15, green: 0.1, blue: 0.3),
                            Color(red: 0.1, green: 0.05, blue: 0.2)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(height: height)
                .overlay(
                    Rectangle()
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Pentagon Shape
struct PentagonShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        let width = rect.width
        let height = rect.height
        
        // Pentagon points (approximation)
        path.move(to: CGPoint(x: width * 0.5, y: 0))
        path.addLine(to: CGPoint(x: width, y: height * 0.38))
        path.addLine(to: CGPoint(x: width * 0.82, y: height))
        path.addLine(to: CGPoint(x: width * 0.18, y: height))
        path.addLine(to: CGPoint(x: 0, y: height * 0.38))
        path.closeSubpath()
        
        return path
    }
}



