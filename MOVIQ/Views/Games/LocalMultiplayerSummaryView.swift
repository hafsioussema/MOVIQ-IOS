import SwiftUI

struct LocalMultiplayerSummaryView: View {
    @ObservedObject var viewModel: LocalMultiplayerViewModel
    let onExit: () -> Void
    
    var ranking: [(String, Int)] {
        viewModel.scores.sorted { $0.value > $1.value }
    }
    
    var totalRounds: Int {
        viewModel.selectedRounds
    }
    
    var body: some View {
        ZStack {
            // Background (Matches Android)
            LinearGradient(
                colors: [
                    Color(red: 0, green: 0, blue: 0),
                    Color(red: 0.14, green: 0, blue: 0.15),
                    Color(red: 0.23, green: 0, blue: 0.40)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(alignment: .center, spacing: 0) {
                // Header Section
                VStack(spacing: 8) {
                    // Victory Pill
                    Text("VICTORY")
                        .font(.system(size: 12, weight: .bold))
                        .tracking(1) // letterSpacing
                        .foregroundColor(Color(red: 0.24, green: 0.39, blue: 1.0)) // #3E64FF
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(Color(red: 0.15, green: 0.16, blue: 0.25)) // #252A40
                        )
                    
                    Text("Game Over")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                    
                    Spacer().frame(height: 8)
                    
                    Text("Rounds: \(totalRounds) • Teams: \(viewModel.groups.count)")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.8))
                }
                .padding(.top, 24)
                
                Spacer().frame(height: 28) // Increased spacer
                
                // Podium Section
                if !ranking.isEmpty {
                    HStack(alignment: .bottom, spacing: 16) {
                        // 2nd Place (Left)
                        if ranking.count >= 2 {
                            let item = ranking[1]
                            let color = viewModel.groups.first(where: { $0.name == item.0 })?.color ?? .gray
                            PodiumSpot(
                                rank: 2,
                                name: item.0,
                                score: item.1,
                                color: color,
                                height: 140
                            )
                        } else {
                             // Balance spacing if only 1 player? No, typical flow centers 1st.
                        }
                        
                        // 1st Place (Center - Tallest)
                        if ranking.count >= 1 {
                            let item = ranking[0]
                            let color = viewModel.groups.first(where: { $0.name == item.0 })?.color ?? .gray
                            PodiumSpot(
                                rank: 1,
                                name: item.0,
                                score: item.1,
                                color: color,
                                height: 220
                            )
                        }
                        
                        // 3rd Place (Right)
                        if ranking.count >= 3 {
                            let item = ranking[2]
                            let color = viewModel.groups.first(where: { $0.name == item.0 })?.color ?? .gray
                            PodiumSpot(
                                rank: 3,
                                name: item.0,
                                score: item.1,
                                color: color,
                                height: 110
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                    
                    Spacer().frame(height: 32)
                    
                    // Other Teams List
                    if ranking.count > 3 {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Other Teams")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white.opacity(0.7))
                            
                            VStack(spacing: 8) {
                                ForEach(3..<ranking.count, id: \.self) { index in
                                    let item = ranking[index]
                                    PlayerScoreRow(name: item.0, score: item.1, rank: index + 1)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }
                
                Spacer()
                
                // Back Button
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
                .padding(.bottom, 24)
            }
        }
    }
}

// MARK: - Components

private struct PodiumSpot: View {
    let rank: Int
    let name: String
    let score: Int
    let color: Color
    let height: CGFloat
    
    var body: some View {
        VStack(spacing: 6) {
            // Avatar + Name Pill
            ZStack(alignment: .bottom) {
                VStack(spacing: 0) {
                    // Crown for 1st place
                    if rank == 1 {
                        Text("👑")
                            .font(.system(size: 28))
                            .offset(y: 4) // Nudge down slightly
                            .zIndex(1)
                    } else {
                        // Spacer to align heads if side by side? 
                        // Android uses Spacer(height: 32) for non-1st place to push down, 
                        // but since we align bottom in HStack, this might happen naturally?
                        // Actually, we want the *bottoms* of the bars to align. 
                        // The bars have fixed height. 
                        // The avatars sit on top of the bars.
                    }
                    
                    // Avatar Circle
                    ZStack {
                        Circle()
                            .fill(color)
                            .frame(width: rank == 1 ? 80 : 65, height: rank == 1 ? 80 : 65)
                        
                        Circle() // Border
                            .stroke(Color.white, lineWidth: 3)
                            .frame(width: rank == 1 ? 80 : 65, height: rank == 1 ? 80 : 65)
                        
                        Text(name.prefix(1).uppercased())
                            .font(.system(size: rank == 1 ? 32 : 24, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                .padding(.bottom, 12) // Space for the overlapped pill
                
                // Name Pill
                Text(name)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(color.opacity(0.9))
                    )
                    .lineLimit(1)
                    .frame(maxWidth: 100)
            }
            .offset(y: 6) // Pull down slightly to touch bar
            .zIndex(1) // Ensure on top of bar
            
            // Bar
            ZStack(alignment: .top) {
                // Gradient Bar
                RoundedCorners(tl: 16, tr: 16, bl: 0, br: 0)
                    .fill(
                        LinearGradient(
                            colors: [color.opacity(0.8), color.opacity(0.2)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: rank == 1 ? 100 : 85, height: height)
                
                // Score inside bar
                VStack(spacing: 0) {
                    Text("\(score)")
                        .font(.system(size: 24, weight: .black))
                        .foregroundColor(.white)
                    
                    Text("POINTS")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(1)
                        .foregroundColor(.white.opacity(0.7))
                }
                .padding(.top, 16)
            }
        }
    }
}

private struct PlayerScoreRow: View {
    let name: String
    let score: Int
    let rank: Int
    
    var body: some View {
        HStack {
            // Rank Circle
            Text("\(rank)")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.white.opacity(0.7))
                .frame(width: 24, height: 24)
                .background(
                    Circle()
                        .fill(Color.white.opacity(0.1))
                )
            
            Spacer().frame(width: 12)
            
            Text(name)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white)
                .lineLimit(1)
            
            Spacer()
            
            Text("\(score) pts")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.06))
        )
    }
}

// Helper Shape for custom rounded corners (top only)
private struct RoundedCorners: Shape {
    var tl: CGFloat = 0.0
    var tr: CGFloat = 0.0
    var bl: CGFloat = 0.0
    var br: CGFloat = 0.0

    func path(in rect: CGRect) -> Path {
        var path = Path()

        let w = rect.size.width
        let h = rect.size.height

        // Make sure we do not exceed the size of the rectangle
        let tr = min(min(self.tr, h/2), w/2)
        let tl = min(min(self.tl, h/2), w/2)
        let bl = min(min(self.bl, h/2), w/2)
        let br = min(min(self.br, h/2), w/2)

        path.move(to: CGPoint(x: w / 2.0, y: 0))
        path.addLine(to: CGPoint(x: w - tr, y: 0))
        path.addArc(center: CGPoint(x: w - tr, y: tr), radius: tr,
                    startAngle: Angle(degrees: -90), endAngle: Angle(degrees: 0), clockwise: false)

        path.addLine(to: CGPoint(x: w, y: h - br))
        path.addArc(center: CGPoint(x: w - br, y: h - br), radius: br,
                    startAngle: Angle(degrees: 0), endAngle: Angle(degrees: 90), clockwise: false)

        path.addLine(to: CGPoint(x: bl, y: h))
        path.addArc(center: CGPoint(x: bl, y: h - bl), radius: bl,
                    startAngle: Angle(degrees: 90), endAngle: Angle(degrees: 180), clockwise: false)

        path.addLine(to: CGPoint(x: 0, y: tl))
        path.addArc(center: CGPoint(x: tl, y: tl), radius: tl,
                    startAngle: Angle(degrees: 180), endAngle: Angle(degrees: 270), clockwise: false)

        path.closeSubpath()

        return path
    }
}
