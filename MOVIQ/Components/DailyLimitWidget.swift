import SwiftUI

struct DailyLimitWidget: View {
    let status: DailyLimitStatus
    var onClaimBonus: () -> Void = {}
    var onOpenDetails: () -> Void = {}
    
    @State private var pulseScale: CGFloat = 1.0
    @State private var isAnimating = false
    
    var progressPercentage: Double {
        let total = Double(status.dailyLimit + status.bonusSpins)
        return total > 0 ? Double(status.spinsUsed) / total : 0
    }
    
    var progressColor: Color {
        switch progressPercentage {
        case 0.75...: return Color(red: 1, green: 0.42, blue: 0.42) // Red warning
        case 0.5...0.75: return Color(red: 1, green: 0.65, blue: 0.0)  // Orange
        default: return Color(red: 0.42, green: 0.30, blue: 0.90)       // Purple
        }
    }
    
    var body: some View {
        VStack(spacing: 12) {
            // Header with streak
            HStack(spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 16))
                        .foregroundColor(Color(red: 1, green: 0.42, blue: 0.42))
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Spins Quotidiens")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white.opacity(0.9))
                        
                        if status.consecutiveDays > 0 {
                            Text("Streak: \(status.consecutiveDays) jours 🔥")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(Color(red: 1, green: 0.85, blue: 0))
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                // Circular counter
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.1), lineWidth: 2)
                    
                    Circle()
                        .stroke(
                            AngularGradient(
                                gradient: Gradient(colors: [
                                    progressColor,
                                    progressColor.opacity(0.6)
                                ]),
                                center: .center,
                                startAngle: .degrees(-90),
                                endAngle: .degrees(270 * progressPercentage - 90)
                            ),
                            lineWidth: 3
                        )
                    
                    Text("\(status.spinsRemaining)")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(progressColor)
                }
                .frame(width: 50, height: 50)
            }
            .padding(12)
            
            // Progress bar
            VStack(alignment: .leading, spacing: 6) {
                Text("Progression")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
                
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.white.opacity(0.1))
                    
                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(red: 0.42, green: 0.30, blue: 0.90),
                                    Color(red: 0.55, green: 0.42, blue: 0.90)
                                ]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: CGFloat(progressPercentage) * (UIScreen.main.bounds.width - 40))
                }
                .frame(height: 8)
                
                HStack {
                    Text("\(status.spinsUsed)/\(status.dailyLimit + status.bonusSpins)")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                    
                    Spacer()
                    
                    if status.bonusSpins > 0 {
                        Text("+\(status.bonusSpins) bonus")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(Color(red: 1, green: 0.85, blue: 0))
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 8)
            
            // Buttons
            HStack(spacing: 8) {
                if !status.claimedDailyBonus && status.spinsRemaining > 0 {
                    Button(action: onClaimBonus) {
                        HStack(spacing: 4) {
                            Image(systemName: "gift.fill")
                                .font(.system(size: 12))
                            Text("Bonus")
                                .font(.system(size: 11, weight: .semibold))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 32)
                        .foregroundColor(Color(red: 1, green: 0.85, blue: 0))
                        .background(Color(red: 1, green: 0.85, blue: 0).opacity(0.2))
                        .cornerRadius(8)
                    }
                    .scaleEffect(pulseScale)
                    .onAppear {
                        withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                            pulseScale = 1.05
                        }
                    }
                }
                
                Button(action: onOpenDetails) {
                    HStack(spacing: 4) {
                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .font(.system(size: 12))
                        Text("Stats")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 32)
                    .foregroundColor(.white.opacity(0.8))
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(8)
                }
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 12)
            
            // Warning
            if !status.canSpin {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(Color(red: 1, green: 0.42, blue: 0.42))
                    
                    Text("Limite atteinte! Revenez demain.")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(Color(red: 1, green: 0.42, blue: 0.42))
                    
                    Spacer()
                }
                .padding(8)
                .background(Color(red: 1, green: 0.42, blue: 0.42).opacity(0.15))
                .cornerRadius(8)
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
            }
        }
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            progressColor.opacity(0.5),
                            progressColor.opacity(0.2)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
        )
    }
}

#Preview {
    DailyLimitWidget(
        status: DailyLimitStatus(
            spinsUsed: 4,
            spinsRemaining: 9,
            dailyLimit: 10,
            bonusSpins: 3,
            consecutiveDays: 7,
            canSpin: true,
            nextResetTime: Date().addingTimeInterval(86400),
            claimedDailyBonus: false,
            unlockedRewards: ["spins_5", "streak_7"]
        )
    )
    .padding()
    .background(
        LinearGradient(
            gradient: Gradient(colors: [
                Color(red: 0.1, green: 0.1, blue: 0.18),
                Color(red: 0.09, green: 0.13, blue: 0.24)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    )
}
