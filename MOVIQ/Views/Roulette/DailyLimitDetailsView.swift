import SwiftUI

struct DailyLimitDetailsView: View {
    let status: DailyLimitStatus?
    let weeklyStats: WeeklyStatsResponse?
    var onClaimBonus: () -> Void = {}
    var onClose: () -> Void = {}
    let isLoading: Bool
    
    @State private var glowOpacity: Double = 0.3
    
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.1, green: 0.1, blue: 0.18),
                    Color(red: 0.09, green: 0.13, blue: 0.24)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            if let status = status {
                ScrollView {
                    VStack(spacing: 16) {
                        // Header
                        HStack {
                            Text("Vos Statistiques")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                            
                            Spacer()
                            
                            Button(action: onClose) {
                                Image(systemName: "xmark")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                        
                        // Main stat card
                        VStack(spacing: 16) {
                            // Mega counter with animation
                            ZStack {
                                // Outer glow
                                Circle()
                                    .fill(Color(red: 0.42, green: 0.30, blue: 0.90).opacity(glowOpacity))
                                    .scaleEffect(1.1)
                                
                                // Inner circle with border
                                Circle()
                                    .stroke(
                                        Color(red: 0.42, green: 0.30, blue: 0.90),
                                        lineWidth: 3
                                    )
                                    .background(
                                        Circle()
                                            .fill(Color(red: 0.42, green: 0.30, blue: 0.90).opacity(0.2))
                                    )
                                
                                VStack(spacing: 4) {
                                    Text("\(status.spinsRemaining)")
                                        .font(.system(size: 48, weight: .bold))
                                        .foregroundColor(Color(red: 0.42, green: 0.30, blue: 0.90))
                                    
                                    Text("Spins")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(.white.opacity(0.7))
                                }
                            }
                            .frame(width: 120, height: 120)
                            .onAppear {
                                withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                                    glowOpacity = 0.6
                                }
                            }
                            
                            // Streak display
                            if status.consecutiveDays > 0 {
                                HStack(spacing: 8) {
                                    Image(systemName: "flame.fill")
                                        .font(.system(size: 16))
                                        .foregroundColor(Color(red: 1, green: 0.85, blue: 0))
                                    
                                    Text("Streak: \(status.consecutiveDays) jours")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(Color(red: 1, green: 0.85, blue: 0))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(Color(red: 1, green: 0.85, blue: 0).opacity(0.15))
                                .cornerRadius(12)
                            }
                            
                            // Progress section
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Progression du jour")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.white.opacity(0.8))
                                
                                let total = status.dailyLimit + status.bonusSpins
                                let progress = total > 0 ? Double(status.spinsUsed) / Double(total) : 0
                                
                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(Color.white.opacity(0.1))
                                    
                                    RoundedRectangle(cornerRadius: 4)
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
                                        .frame(width: CGFloat(progress) * (UIScreen.main.bounds.width - 48))
                                }
                                .frame(height: 8)
                                
                                HStack {
                                    Text("\(status.spinsUsed)/\(total)")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(.white.opacity(0.6))
                                    
                                    Spacer()
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                        .padding(.vertical, 24)
                        .background(Color.white.opacity(0.05))
                        .cornerRadius(20)
                        .padding(.horizontal, 16)
                        
                        Spacer().frame(height: 8)
                        
                        // Rewards section
                        if !status.unlockedRewards.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("🏆 Récompenses Débloquées")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                                
                                ForEach(status.unlockedRewards, id: \.self) { reward in
                                    RewardBadgeView(reward: reward)
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                        
                        // Bonus card
                        if !status.claimedDailyBonus {
                            VStack(spacing: 12) {
                                Image(systemName: "gift.fill")
                                    .font(.system(size: 40))
                                    .foregroundColor(Color(red: 1, green: 0.85, blue: 0))
                                
                                Text("Bonus Quotidien Disponible!")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(Color(red: 1, green: 0.85, blue: 0))
                                
                                Text("Réclamez \(3 + (status.consecutiveDays - 1) / 2) spins bonus supplémentaires")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(.white.opacity(0.8))
                                    .multilineTextAlignment(.center)
                                
                                Button(action: onClaimBonus) {
                                    Text(isLoading ? "⏳" : "Réclamer")
                                        .font(.system(size: 14, weight: .bold))
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 44)
                                        .foregroundColor(Color(red: 0.1, green: 0.1, blue: 0.18))
                                        .background(Color(red: 1, green: 0.85, blue: 0))
                                        .cornerRadius(10)
                                }
                                .disabled(isLoading)
                            }
                            .padding(.vertical, 16)
                            .padding(.horizontal, 16)
                            .background(Color(red: 1, green: 0.85, blue: 0).opacity(0.1))
                            .cornerRadius(16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(
                                        Color(red: 1, green: 0.85, blue: 0).opacity(0.5),
                                        lineWidth: 2
                                    )
                            )
                            .padding(.horizontal, 16)
                        }
                        
                        Spacer().frame(height: 24)
                        
                        // Footer
                        Text("Les spins se réinitialisent chaque jour à minuit (heure locale)")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.5))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 16)
                            .padding(.bottom, 32)
                    }
                }
            } else if isLoading {
                ProgressView()
                    .progressViewStyle(.circular)
                    .tint(Color(red: 0.42, green: 0.30, blue: 0.90))
            }
        }
    }
}

struct RewardBadgeView: View {
    let reward: String
    @State private var scale: CGFloat = 1.0
    
    var rewardName: String {
        switch reward {
        case let s where s.contains("spins_5"): return "🎲 Maître des 5 Spins"
        case let s where s.contains("spins_max"): return "⚡ Utilisé Tous les Spins!"
        case let s where s.contains("streak_7"): return "🔥 Semaine Complète"
        case let s where s.contains("streak_30"): return "👑 Champion 30 Jours"
        default: return "🏆 \(reward)"
        }
    }
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "star.fill")
                .font(.system(size: 16))
                .foregroundColor(Color(red: 1, green: 0.85, blue: 0))
            
            Text(rewardName)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
            
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color(red: 1, green: 0.85, blue: 0).opacity(0.15))
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(
                    Color(red: 1, green: 0.85, blue: 0).opacity(0.3),
                    lineWidth: 1
                )
        )
        .scaleEffect(scale)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                scale = 1.02
            }
        }
    }
}

#Preview {
    DailyLimitDetailsView(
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
        ),
        weeklyStats: nil,
        isLoading: false
    )
}
